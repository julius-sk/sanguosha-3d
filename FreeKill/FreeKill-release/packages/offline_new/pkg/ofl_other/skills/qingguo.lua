local qingguo = fk.CreateSkill {
  name = "ofl__qingguo",
}

Fk:loadTranslationTable{
  ["ofl__qingguo"] = "倾国",
  [":ofl__qingguo"] = "可用任意手牌当【闪】。",

  ["#ofl__qingguo"] = "倾国：将一张手牌当【闪】使用或打出。",
}

qingguo:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "jink",
  prompt = "#ofl__qingguo",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("jink")
    c.skillName = qingguo.name
    c:addSubcard(cards[1])
    return c
  end,
})

qingguo:addAI(nil, "vs_skill")

return qingguo
