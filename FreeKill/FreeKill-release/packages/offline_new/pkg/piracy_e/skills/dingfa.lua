
local dingfa = fk.CreateSkill {
  name = "ofl__dingfa",
}

Fk:loadTranslationTable{
  ["ofl__dingfa"] = "定法",
  [":ofl__dingfa"] = "弃牌阶段结束时，若此回合有伤害牌进入弃牌堆，你弃置一名其他角色一张牌。",

  ["#ofl__dingfa-choose"] = "定法：弃置一名其他角色一张牌",
}

dingfa:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dingfa.name) and player.phase == Player.Discard and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if info.beforeCard.is_damage_card then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn)> 0 and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = dingfa.name,
      prompt = "#ofl__dingfa-choose",
      cancelable = false,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = dingfa.name,
    })
    room:throwCard(card, dingfa.name, to, player)
  end,
})

return dingfa
