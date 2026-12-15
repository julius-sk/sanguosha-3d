
local xiayong = fk.CreateSkill {
  name = "wzzz__xiayong",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__xiayong_1v2"
    else
      return "wzzz__xiayong_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__xiayong"] = "狭勇",
  [":wzzz__xiayong"] = "结束阶段，若你本回合使用过的【杀】和【决斗】均对目标角色造成过伤害，你可以摸等同于这些牌造成伤害总数的牌。<br>"..
  "若为团队模式，此技能发动时机修改为出牌阶段结束时。",

  [":wzzz__xiayong_role"] = "结束阶段，若你本回合使用过的【杀】和【决斗】均对目标角色造成过伤害，你可以摸等同于这些牌造成伤害总数的牌。",
  [":wzzz__xiayong_1v2"] = "出牌阶段结束时，若你本回合使用过的【杀】和【决斗】均对目标角色造成过伤害，你可以摸等同于这些牌造成伤害总数的牌。",

  ["$wzzz__xiayong1"] = "",
  ["$wzzz__xiayong2"] = "",
}

xiayong:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xiayong.name) and player.phase == Player.Finish and
      not (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) then
      local yes, n = true, 0
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        if use.from == player and (use.card.trueName == "slash" or use.card.trueName == "duel") then
          if use.damageDealt then
            local tmp = n
            for _, p in ipairs(use.tos) do
              if use.damageDealt[p] then
                n = n + use.damageDealt[p]
              end
            end
            if n == tmp then
              yes = false
              return true
            end
          else
            yes = false
            return true
          end
        end
      end, Player.HistoryTurn)
      if yes and n > 0 then
        event:setCostData(self, { choice = n })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(event:getCostData(self).choice, xiayong.name)
  end,
})

xiayong:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xiayong.name) and player.phase == Player.Play and
      (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) then
      local yes, n = true, 0
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        if use.from == player and (use.card.trueName == "slash" or use.card.trueName == "duel") then
          if use.damageDealt then
            local tmp = n
            for _, p in ipairs(use.tos) do
              if use.damageDealt[p] then
                n = n + use.damageDealt[p]
              end
            end
            if n == tmp then
              yes = false
              return true
            end
          else
            yes = false
            return true
          end
        end
      end, Player.HistoryTurn)
      if yes and n > 0 then
        event:setCostData(self, { choice = n })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(event:getCostData(self).choice, xiayong.name)
  end,
})

return xiayong
