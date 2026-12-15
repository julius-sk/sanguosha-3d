
local wusheng = fk.CreateSkill{
  name = "ofl2__wusheng",
}

Fk:loadTranslationTable{
  ["ofl2__wusheng"] = "武圣",
  [":ofl2__wusheng"] = "你可以将一张红色牌当【杀】或【酒】使用或打出；你使用<font color='red'>♦</font>【杀】无距离限制。",

  ["#ofl2__wusheng"] = "武圣：你可以将红色牌当【杀】或【酒】使用或打出",

  ["$ofl2__wusheng1"] = "敌酋虽勇，亦非关某一合之将！",
  ["$ofl2__wusheng2"] = "酒且斟下，关某片刻便归。",
  ["$ofl2__wusheng3"] = "煮酒待温方适饮！",
}

wusheng:addEffect("viewas", {
  anim_type = "offensive",
  mute_card = true,
  pattern = "slash,analeptic",
  prompt = "#ofl2__wusheng",
  interaction = function (self, player)
    local all_names = {"slash", "analeptic"}
    local names = player:getViewAsCardNames(wusheng.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = wusheng.name
    return card
  end,
})

wusheng:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card)
    return player:hasSkill(wusheng.name) and card and card:matchVSPattern("slash|.|diamond")
  end,
})

return wusheng
