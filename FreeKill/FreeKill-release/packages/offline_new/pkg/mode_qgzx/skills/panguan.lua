
local panguan = fk.CreateSkill {
  name = "panguan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["panguan"] = "判官",
  [":panguan"] = "锁定技，你不能成为延时类锦囊牌的目标。",

  ["$panguan"] = "世俗杂事，吾皆可判。",
}

panguan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:hasSkill(panguan.name) and card and card.sub_type == Card.SubtypeDelayedTrick
  end,
})

return panguan
