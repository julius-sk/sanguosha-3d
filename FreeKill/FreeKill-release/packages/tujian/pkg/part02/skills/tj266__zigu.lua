-- General: 孙綝 (tj266__sunchen) / Skill: 自固 (tj266__zigu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zigu.lua (FreeKill community package, GPL-3.0)
local tj266__zigu = fk.CreateSkill {
  name = "tj266__zigu",
}

Fk:loadTranslationTable{
  ["tj266__zigu"] = "自固",
  [":tj266__zigu"] = "出牌阶段限一次，你可以弃置一张牌并获得场上一张装备牌。若你未因此法获得其他角色的牌，你摸一张牌。",

  ["#tj266__zigu"] = "自固：你可以弃置一张牌，然后获得场上一张装备牌",
  ["#tj266__zigu-choose"] = "自固：选择一名角色，获得其场上一张装备牌",
  ["#tj266__zigu-prey"] = "自固：获得 %dest 场上一张装备牌",

}

tj266__zigu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj266__zigu",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj266__zigu.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, tj266__zigu.name, player, player)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p)
      return #p:getCardIds("e") > 0
    end)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj266__zigu-choose",
        skill_name = tj266__zigu.name,
        cancelable = false,
      })[1]
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "e",
        skill_name = tj266__zigu.name,
        prompt = "#tj266__zigu-prey::"..to.id,
      })
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, tj266__zigu.name, nil, true, player)
    end
    if not player.dead then
      -- 十周年有防止移动的效果，须检测真实移动
      local current = room.logic:getCurrentEvent()
      if #room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
        if e.parent == current then
          for _, move in ipairs(e.data) do
            if move.to == player and move.toArea == Player.Hand and move.skillName == tj266__zigu.name and move.from and move.from ~= player then
              if #move.moveInfo > 0 then
                return true
              end
            end
          end
        end
      end, current.id) == 0 then
        player:drawCards(1, tj266__zigu.name)
      end
    end
  end,
})

-- AI: only when an enemy has equipment to take; discard my cheapest card (no peach)
tj266__zigu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if not table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) and #p:getCardIds("e") > 0 end) then
      return
    end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, {} }, 60
  end,
})
-- AI: the enemy with the most equipment (else myself: take back my own and draw)
tj266__zigu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("e") > #best:getCardIds("e")) then best = p end
    end
    best = best or (table.contains(targets, ai.player) and ai.player) or targets[1]
    return best and { best } or {}, 1
  end,
})

return tj266__zigu
