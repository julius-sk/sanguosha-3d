
local heyun = fk.CreateSkill {
  name = "ofl_shi__heyun",
}

Fk:loadTranslationTable{
  ["ofl_shi__heyun"] = "合韵",
  [":ofl_shi__heyun"] = "出牌阶段，你可以选择一名与你有相同技能的角色，然后你失去一个技能并令其摸两张牌并回复1点体力。",

  ["#ofl_shi__heyun"] = "合韵：失去一个技能，令一名角色摸两张牌并回复1点体力",
}

heyun:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl_shi__heyun",
  card_num = 0,
  target_num = 1,
  interaction = function (self, player)
    return UI.ComboBox { choices = player:getSkillNameList() }
  end,
  can_use = Util.TrueFunc,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and
      table.hasIntersection(to_select:getSkillNameList(), player:getSkillNameList())
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:handleAddLoseSkills(player, "-" .. self.interaction.data)
    if target.dead then return end
    target:drawCards(2, heyun.name)
    if target.dead then return end
    room:recover{
      who = target,
      num = 1,
      recoverBy = player,
      skillName = heyun.name,
    }
  end,
})

return heyun
