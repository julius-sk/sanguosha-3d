local paiyi = fk.CreateSkill{
  name = "ofl_wenxin__paiyi",
}

Fk:loadTranslationTable{
  ["ofl_wenxin__paiyi"] = "排异",
  [":ofl_wenxin__paiyi"] = "出牌阶段，你可以将一张“心”当【无中生有】使用。",

  ["#ofl_wenxin__paiyi"] = "排异：你可以将一张“心”当【无中生有】使用",
}

paiyi:addEffect("viewas", {
  anim_type = "drawcard",
  prompt = "#ofl_wenxin__paiyi",
  expand_pile = "zhonghui_heart",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|zhonghui_heart",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("ex_nihilo")
    c.skillName = paiyi.name
    c:addSubcard(cards[1])
    return c
  end,
})

return paiyi
