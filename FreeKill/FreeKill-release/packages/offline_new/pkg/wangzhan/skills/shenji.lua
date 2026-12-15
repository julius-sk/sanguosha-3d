
local shenji = fk.CreateSkill {
  name = "wzzz__shenji",
}

Fk:loadTranslationTable {
  ["wzzz__shenji"] = "神戟",
  [":wzzz__shenji"] = "若你的装备区里没有武器牌，你使用【杀】可以额外选择至多两名角色为目标。",

  ["#wzzz__shenji-choose"] = "神戟：你可以为此%arg额外指定至多两个目标",

  ["$wzzz__shenji1"] = "杂鱼们，都去死吧！",
  ["$wzzz__shenji2"] = "竟想赢我，痴人说梦！",
}

shenji:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenji.name) and
      data.card.trueName == "slash" and #data:getExtraTargets() > 0 and
      #player:getEquipCards(Card.SubtypeWeapon) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 2,
      targets = data:getExtraTargets(),
      skill_name = shenji.name,
      prompt = "#wzzz__shenji-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

return shenji
