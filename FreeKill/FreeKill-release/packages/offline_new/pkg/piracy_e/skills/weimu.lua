local weimu = fk.CreateSkill {
  name = "ofl_ex2__weimu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl_ex2__weimu"] = "帷幕",
  [":ofl_ex2__weimu"] = "锁定技，你不能成为黑色锦囊牌的目标；当你于回合内受到伤害时，防止之并摸一张牌。",

  ["$ofl_ex2__weimu1"] = "狡兔尚有三窟，何况九尾狐乎？",
  ["$ofl_ex2__weimu2"] = "你们的伎俩，动不了我一根汗毛。",
  ["$ofl_ex2__weimu3"] = "行于中道，谋以肃身。",
  ["$ofl_ex2__weimu4"] = "刚德克就，执心决断。",
}

weimu:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weimu.name) and
      player.room:getCurrent() == player
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player:drawCards(1, weimu.name)
  end,
})

weimu:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:hasSkill(weimu.name) and card and card.type == Card.TypeTrick and card:matchVSPattern(".|.|black")
  end,
})

return weimu