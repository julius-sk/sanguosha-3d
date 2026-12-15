
local guimei = fk.CreateSkill {
  name = "guimei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["guimei"] = "鬼魅",
  [":guimei"] = "锁定技，你不能成为延时锦囊牌的目标。",
}

guimei:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:hasSkill(guimei.name) and card and card.sub_type == Card.SubtypeDelayedTrick
  end,
})

return guimei
