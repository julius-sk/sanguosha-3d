
local tianming = fk.CreateSkill {
  name = "ty_m__tianming",
}

Fk:loadTranslationTable {
  ["ty_m__tianming"] = "天命",
  [":ty_m__tianming"] = "当你成为【杀】的目标后，你可以弃置一张牌，然后摸两张牌。",

  ["#ty_m__tianming-invoke"] = "天命：你可以弃置一张牌，然后摸两张牌",
  ["#ty_m__tianming-draw"] = "天命：你可以摸两张牌",

  ["$ty_m__tianming1"] = "皇汉国祚，千年不息！",
  ["$ty_m__tianming2"] = "朕乃大汉皇帝，天命之子！",
}

tianming:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianming.name) and
      data.card.trueName == "slash"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if not table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      if room:askToSkillInvoke(player, {
        skill_name = tianming.name,
        prompt = "#ty_m__tianming-draw",
      }) then
        event:setCostData(self, nil)
        return true
      end
    else
      local card = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tianming.name,
        cancelable = true,
        prompt = "#ty_m__tianming-invoke",
        skip = true,
      })
      if #card > 0 then
        event:setCostData(self, { cards = card })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if event:getCostData(self) then
      room:throwCard(event:getCostData(self).cards, tianming.name, player, player)
    end
    if not player.dead then
      player:drawCards(2, tianming.name)
    end
  end,
})

return tianming
