local duduan = fk.CreateSkill {
  name = "impasse_duduan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["impasse_duduan"] = "独断",
  [":impasse_duduan"] = "锁定技，你不能成为延时锦囊牌的目标。",
}

duduan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    if to:hasSkill(duduan.name) and card then
      return card.sub_type == Card.SubtypeDelayedTrick
    end
  end,
})

return duduan
