
local xiangrui = fk.CreateSkill {
  name = "xiangrui",
}

Fk:loadTranslationTable{
  ["xiangrui"] = "祥瑞",
  [":xiangrui"] = "你可以将<font color='red'>♥</font>牌当【五谷丰登】使用；" ..
  "你可以将【桃】当【无中生有】使用。",

  ["#xiangrui"] = "祥瑞：你可以将<font color='red'>♥</font>牌当【五谷丰登】、将【桃】当【无中生有】使用",
}

xiangrui:addEffect("viewas", {
  anim_type = "support",
  pattern = "amazing_grace,ex_nihilo",
  prompt = "#xiangrui",
  interaction = function(self, player)
    local all_names = { "amazing_grace", "ex_nihilo" }
    local names = player:getViewAsCardNames(xiangrui.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name, selected)
    local ret = {
      max_num = 1,
      min_num = 1,
    }
    if card_name == "amazing_grace" then
      ret.pattern = ".|.|heart"
    elseif card_name == "ex_nihilo" then
      ret.pattern = "peach"
    end
    return ret
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = xiangrui.name
    card:addSubcard(cards[1])
    return card
  end,
})

return xiangrui
