
local yanxiao = fk.CreateSkill {
  name = "ofl_evil__yanxiao",
}

Fk:loadTranslationTable{
  ["ofl_evil__yanxiao"] = "魇啸",
  [":ofl_evil__yanxiao"] = "一名角色于其出牌阶段使用【杀】时，令此【杀】不计入次数，然后若此【杀】为红色，你摸一张牌。",
}

yanxiao:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yanxiao.name) and target.phase == Player.Play and
      data.card.trueName == "slash"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    if not data.extraUse then
      target:addCardUseHistory(data.card.trueName, -1)
      data.extraUse = true
    end
    if data.card.color == Card.Red then
      player:drawCards(1, yanxiao.name)
    end
  end,
})

return yanxiao
