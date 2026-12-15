-- General: 谋凌统 (tj213__moulingtong) / Skill: 旋风 (tj213__xuanfeng)
-- adapted from tenyear/pkg/tenyear_ex/skills/xuanfeng.lua (FreeKill community package, GPL-3.0)
local xuanfeng = fk.CreateSkill {
  name = "tj213__xuanfeng",
}

Fk:loadTranslationTable{
  ["tj213__xuanfeng"] = "旋风",
  [":tj213__xuanfeng"] = "当你于弃牌阶段弃置过至少两张牌，或当你失去装备区里的牌后，你可以弃置至多两名其他角色的共计两张牌。然后若此时是你的回合内，你可以对其中一个目标造成1点伤害；此时是你的回合外，你可以获得1点护甲。",

  ["#tj213__xuanfeng-choose"] = "旋风：你可以依次弃置一至两名其他角色的共计两张牌",
  ["#tj213__xuanfeng-damage"] = "旋风：你可以对其中一名角色造成1点伤害",
  ["#tj213__xuanfeng-shield"] = "旋风：你可以获得1点护甲",

}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = xuanfeng.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj213__xuanfeng-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local tos = {to}
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = xuanfeng.name,
    })
    room:throwCard(card, xuanfeng.name, to, player)
    if player.dead then return false end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    if #targets > 0 then
      to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj213__xuanfeng-choose",
      skill_name = xuanfeng.name,
      cancelable = true,
      })
      if #to > 0 then
        to = to[1]
        card = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = xuanfeng.name,
        })
        room:throwCard(card, xuanfeng.name, to, player)
        table.insertIfNeed(tos, to)
      end
    end
    if room.current == player and not player.dead then
      tos = table.filter(tos, function (p)
        return not p.dead
      end)
      if #tos > 0 then
        to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = tos,
          skill_name = xuanfeng.name,
          prompt = "#tj213__xuanfeng-damage",
          cancelable = true,
        })
        if #to > 0 then
          room:damage{
            from = player,
            to = to[1],
            damage = 1,
            skillName = xuanfeng.name,
          }
        end
      end
    elseif room.current ~= player and not player.dead then
      if room:askToSkillInvoke(player, {
        skill_name = xuanfeng.name,
        prompt = "#tj213__xuanfeng-shield",
      }) then
        room:changeShield(player, 1)
      end
    end
  end,
}

xuanfeng:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xuanfeng.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip then
              return table.find(player.room:getOtherPlayers(player, false), function (p)
                return not p:isNude()
              end)
            end
          end
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

xuanfeng:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xuanfeng.name) and player.phase == Player.Discard and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isNude()
      end) then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand then
                n = n + 1
                if n > 1 then return true end
              end
            end
          end
        end
      end, Player.HistoryPhase)
      return n > 1
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI：只弃敌人的牌（先挑牌多的）；回合内对其中收益最高的敌人造成伤害；回合外要护甲。
xuanfeng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v
        if prompt:startsWith("#tj213__xuanfeng-damage") then
          v = ai:getBenefitOfEvents(function(logic)
            logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
          end)
        else
          v = #p:getCardIds("he") + #p:getCardIds("e")
        end
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { best }, best_val end
    return {}, 0
  end,
})
xuanfeng:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return xuanfeng
