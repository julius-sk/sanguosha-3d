
local kuangfei = fk.CreateSkill {
  name = "ofl__kuangfei",
}

Fk:loadTranslationTable{
  ["ofl__kuangfei"] = "狂沸",
  [":ofl__kuangfei"] = "出牌阶段，你可以摸一张牌。",

  ["#ofl__kuangfei"] = "狂沸：摸一张牌！",
}

kuangfei:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ofl__kuangfei",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    effect.from:drawCards(1, kuangfei.name)
  end
})

return kuangfei
