-- 李昭仪 (tj182__lizhaoyi) / 明节 (tj182__mingjie)
-- adapted from tenyear/pkg/tenyear_huicui/skills/mingjiel.lua (FreeKill community package, GPL-3.0)

local mingjie = fk.CreateSkill {
  name = "tj182__mingjie",
}

Fk:loadTranslationTable{
  ["tj182__mingjie"] = "明节",
  [":tj182__mingjie"] = "游戏开始时，你选择一名其他角色。你与其获得对方弃牌阶段弃置的牌。当你/其的阶段被跳过时，你与其各摸两张牌，然后你/其可以令对方防止下次受到的伤害。当其死亡时，你死亡。",

  ["#tj182__mingjie-choose"] = "明节：选择一名其他角色",
  ["@@tj182__mingjie"] = "明节",
  ["#tj182__mingjie-defensive"] = "明节：是否令 %dest 防止下次受到的伤害？",

}

mingjie:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingjie.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = room:getOtherPlayers(player, false)
    if #tos > 0 then
      tos = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = 1,
        prompt = "#tj182__mingjie-choose",
        skill_name = mingjie.name,
        cancelable = false,
      })
    end
    --所有角色可见
    room:setPlayerMark(player, mingjie.name, tos[1])
    room:setPlayerMark(tos[1], "@@tj182__mingjie", 1)
  end,
})

mingjie:addEffect(fk.EventPhaseChanging, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mingjie.name) then
      local to = player:getMark(mingjie.name)
      if to == 0 or to.dead then return end
      --只计算额定阶段
      if (target == player or target == to) and data.reason == "game_rule" then
        local mark = player:getTableMark("mingjie_phases-turn")
        local phases = {}
        local current_turn = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
        if current_turn then
          for i = 1, current_turn.data.phase_index, 1 do
            local phase_data = current_turn.data.phase_table[i]
            local phase = phase_data.phase
            if phase_data.reason == "game_rule" and phase_data.skipped and not table.contains(mark, phase) then
              table.insertIfNeed(phases, phase)
            end
          end
        end
        if #phases > 0 then
          event:setCostData(self, { extra_data = phases })
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local phases = event:getCostData(self).extra_data
    local mark = player:getTableMark("mingjie_phases-turn")
    table.insertTable(mark, phases)
    room:setPlayerMark(player, "mingjie_phases-turn", mark)

    --神秘设定，在这里恢复娴辅的选项
    mark = player:getTableMark("tj182__xianfu")
    for _, phase in ipairs(phases) do
      table.removeOne(mark, phase)
    end
    room:setPlayerMark(player, "tj182__xianfu", mark)

    local x = #phases * 2
    --固定你先摸牌
    player:drawCards(x, mingjie.name)
    --摸2途中失去技能了如何？
    local to = player:getMark(mingjie.name)
    if to ~= 0 and not to.dead then
      to:drawCards(x, mingjie.name)
    end
    if not (player.dead or target.dead) then
      local dest = (target == player) and to or player
      --标记不可见
      mark = player:getTableMark("tj182__mingjie_defensive")
      if not table.contains(mark, dest) and room:askToSkillInvoke(target, {
        skill_name = mingjie.name,
        prompt = "#tj182__mingjie-defensive::"..dest.id,
      }) then
        table.insert(mark, dest)
        room:setPlayerMark(player, "tj182__mingjie_defensive", mark)
      end
    end
  end,
})

mingjie:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingjie.name) and table.contains(player:getTableMark("tj182__mingjie_defensive"), target)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removeTableMark(player, "tj182__mingjie_defensive", target)
    data:preventDamage()
  end,
})

--同立世
mingjie:addEffect(fk.BeforeCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mingjie.name) then
      local src = player:getMark(mingjie.name)
      if src == 0 or src.dead then return end
      local current = player.room.current
      if current.phase ~= Player.Discard then return end
      if current == src then
        src = player
      elseif current ~= player then
        return
      end
      local cards = {}
      for _, move in ipairs(data) do
        if move.from == current and move.toArea == Card.DiscardPile and
          move.moveReason == fk.ReasonDiscard and move.skillName == "phase_discard" then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              table.insert(cards, info.cardId)
            end
          end
        end
      end
      if #cards > 0 then
        event:setCostData(self, { cards = cards, tos = { src } })
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local handcards = room.current:getCardIds("h")
    local cards = table.filter(event:getCostData(self).cards, function(id)
      return table.contains(handcards, id)
    end)
    if #cards > 0 then
      local to = event:getCostData(self).tos[1]
      room:obtainCard(to, cards, false, (to == player) and fk.ReasonPrey or fk.ReasonGive, player, mingjie.name)
    end
  end,
})

mingjie:addEffect(fk.Death, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingjie.name) and player:getMark(mingjie.name) == target
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:killPlayer({
      who = player,
    })
  end,
})

mingjie:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "tj182__mingjie_defensive", 0)
  local to = player:getMark(mingjie.name)
  if to ~= 0 then
    room:setPlayerMark(player, mingjie.name, 0)
    if table.every(room.alive_players, function(p)
      return p:getMark(mingjie.name) ~= to
    end) then
      room:setPlayerMark(to, "@@tj182__mingjie", 0)
    end
  end
end)

local AI = Fk.Ltk.AI

-- AI：开局选体力（上限）最高的队友（其死亡你也死亡）；“防止下次伤害”只给队友，免费所以总给。
mingjie:addAI(AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p.hp + p.maxHp > best.hp + best.maxHp) then best = p end
    end
    best = best or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})
mingjie:addAI(AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local parts = ai.data[2]:split(":")  -- "#tj182__mingjie-defensive::<id>"
    local to = ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return mingjie
