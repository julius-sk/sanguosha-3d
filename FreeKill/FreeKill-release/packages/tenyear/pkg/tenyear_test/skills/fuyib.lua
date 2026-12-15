
local fuyib = fk.CreateSkill {
  name = "fuyib",
}

Fk:loadTranslationTable{
  ["fuyib"] = "赴义",
  [":fuyib"] = "你距离1以内的角色成为伤害牌的唯一目标后，你可以与其从牌堆顶或牌堆底各摸一张牌。",

  ["#fuyib-invoke"] = "赴义：你可以与 %dest 从牌堆顶或牌堆底各摸一张牌",

  ["$fuyib1"] = "",
  ["$fuyib2"] = "",
}

fuyib:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fuyib.name) and
      data.card.is_damage_card and data:isOnlyTarget(target) and
      player:compareDistance(target, 1, "<=")
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "Top", "Bottom" },
      skill_name = fuyib.name,
      prompt = "#fuyib-invoke::"..target.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      choice = "Top" and "top" or "bottom"
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    player:drawCards(1, fuyib.name, choice)
    if not target.dead then
      target:drawCards(1, fuyib.name, choice)
    end
  end,
})

return fuyib
