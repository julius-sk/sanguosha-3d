local kuangbao = fk.CreateSkill {
  name = "ofl__kuangbao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__kuangbao"] = "狂暴",
  [":ofl__kuangbao"] = "锁定技，当你造成或受到伤害时，若伤害来源的手牌数大于受伤角色，则此伤害+1，且造成伤害的牌不计入次数。"
}

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuangbao.name) and
      data.from and data.from:getHandcardNum() > data.to:getHandcardNum()
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
    if data.card then
      local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use and use.data.card == data.card and not use.data.extraUse then
        use.data.extraUse = true
        data.from:addCardUseHistory(data.card.trueName, -1)
      end
    end
  end,
}
kuangbao:addEffect(fk.DamageCaused, spec)
kuangbao:addEffect(fk.DamageInflicted, spec)

return kuangbao
