
local weimu = fk.CreateSkill {
  name = "ty_m__weimu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ty_m__weimu"] = "帷幕",
  [":ty_m__weimu"] = "锁定技，你不能被选择为黑色锦囊牌的目标。当你受到伤害后，若此时并非伤害来源的回合，你摸两张牌。",

  ["$ty_m__weimu1"] = "",
  ["$ty_m__weimu2"] = "",
}

weimu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weimu.name) and
      data.from and player.room:getCurrent() ~= data.from
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, weimu.name)
  end,
})

weimu:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:hasSkill(weimu.name) and card and card.type == Card.TypeTrick and card.color == Card.Black
  end,
})

return weimu