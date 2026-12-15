
local xuye = fk.CreateSkill {
  name = "ofl_shi__xuye",
}

Fk:loadTranslationTable{
  ["ofl_shi__xuye"] = "蓄业",
  [":ofl_shi__xuye"] = "当手牌数全场最少的角色受到伤害后，你可以令其摸两张牌，然后你获得其区域里一张牌。",

  ["#ofl_shi__xuye-invoke"] = "蓄业：你可以令 %dest 摸两张牌，你获得其区域内一张牌",
  ["#ofl_shi__xuye-prey"] = "蓄业：获得 %dest 区域内一张牌",

  ["$ofl_shi__xuye1"] = "今请鉴吾忠心，君子岂可为小人所误！",
  ["$ofl_shi__xuye2"] = "米贼屡屡犯边，州牧当知屯军之重。",
  ["$ofl_shi__xuye3"] = "今当广召精兵，以御米贼之变。",
}

xuye:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(xuye.name) and not target.dead and
      table.every(player.room.alive_players, function (p)
        return p:getHandcardNum() >= target:getHandcardNum()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = xuye.name,
      prompt = "#ofl_shi__xuye-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    target:drawCards(2, xuye.name)
    if player.dead or target.dead or
      target:isAllNude() or (target == player and #player:getCardIds("ej") == 0) then
        return
      end
    local card = room:askToChooseCard(player, {
      target = target,
      flag = target == player and "ej" or "hej",
      skill_name = xuye.name,
      prompt = "#ofl_shi__xuye-prey::"..target.id,
    })
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, xuye.name, nil, false, player)
  end,
})

return xuye
