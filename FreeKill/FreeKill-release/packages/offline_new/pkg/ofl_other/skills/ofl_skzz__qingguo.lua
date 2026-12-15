
local qingguo = fk.CreateSkill {
  name = "ofl_skzz__qingguo",
}

Fk:loadTranslationTable{
  ["ofl_skzz__qingguo"] = "倾国",
  [":ofl_skzz__qingguo"] = "你可以将黑色牌当【闪】使用或打出。",

  ["#ofl_skzz__qingguo"] = "倾国：你可以将黑色牌当【闪】使用或打出",

  ["$ofl_skzz__qingguo1"] = "倾国倾城，变幻随心。",
  ["$ofl_skzz__qingguo2"] = "咸姣丽以蛊媚兮，增嫮眼而蛾眉。",
}

qingguo:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "jink",
  prompt = "#ofl_skzz__qingguo",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("jink", nil, nil, qingguo.name, cards)
  end,
})

return qingguo
