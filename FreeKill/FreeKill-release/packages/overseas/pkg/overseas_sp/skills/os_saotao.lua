local osSaotao = fk.CreateSkill {
  name = "os__saotao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["os__saotao"] = "扫讨",
  [":os__saotao"] = "锁定技，你使用的【杀】和普通锦囊牌不能被响应。",
}

osSaotao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and 
      player:hasSkill(osSaotao.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return osSaotao
