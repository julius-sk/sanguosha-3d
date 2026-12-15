local wuyiz = fk.CreateSkill {
  name = "wuyiz",
}

Fk:loadTranslationTable {
  ["wuyiz"] = "武翊",
  [":wuyiz"] = "若你从手牌使用或打出过的基本牌名数大于等于：<br>" ..
      "1，每轮限一次，你可以视为使用一张【杀】或【闪】；<br>" ..
      "2，你使用基本牌无次数限制；<br>" ..
      "3，你使用基本牌无距离限制；<br>" ..
      "4，你的手牌数始终为4。",

  ["@$wuyiz"] = "武翊",
  ["#wuyiz"] = "武翊：你可以视为使用一张【杀】或【闪】",

  ["$wuyiz1"] = "年少自仗心胆，扬名岂须待时？",
  ["$wuyiz2"] = "海角终有尽，天涯必可及！",
  ["$wuyiz3"] = "百战征袍不染，枪破万军无还！",
  ["$wuyiz4"] = "勇略已超天下将，再炽心气问天高！",
  ["$wuyiz5"] = "见吾银枪白马，当知胜负已分。",
  ["$wuyiz6"] = "此战胜已在胸，自立不败之地。",
}

wuyiz:addEffect("viewas", {
  audio_index = { 5, 6 },
  pattern = "slash,jink",
  prompt = "#wuyiz",
  interaction = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function(name)
      return Fk:cloneCard(name).trueName == "slash"
    end)
    table.insert(all_names, "jink")
    local names = player:getViewAsCardNames(wuyiz.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  view_as = function(self)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = wuyiz.name
    return card
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("@$wuyiz") >= 1 and
        player:usedEffectTimes(self.name, Player.HistoryRound) == 0 and
        #player:getViewAsCardNames(wuyiz.name, { "slash" }) > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getTableMark("@$wuyiz") >= 1 and
        player:usedEffectTimes(self.name, Player.HistoryRound) == 0 and
        #player:getViewAsCardNames(wuyiz.name, { "slash", "jink" }) > 0
  end,
})

local spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuyiz.name, true) and
      data.card.type == Card.TypeBasic and data:isUsingHandcard(player)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@$wuyiz", data.card.trueName)
  end,
}
wuyiz:addEffect(fk.CardUsing, spec)
wuyiz:addEffect(fk.CardResponding, spec)

wuyiz:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return player:hasSkill(wuyiz.name) and card and card.type == Card.TypeBasic and
        #player:getTableMark("@$wuyiz") >= 3
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return player:hasSkill(wuyiz.name) and card and card.type == Card.TypeBasic and
        #player:getTableMark("@$wuyiz") >= 2
  end,
})

wuyiz:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  audio_index = { 1, 2, 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wuyiz.name) and #player:getTableMark("@$wuyiz") >= 4 and player:getHandcardNum() ~= 4
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local num = 4 - player:getHandcardNum()
    if num > 0 then
      player:drawCards(num, wuyiz.name)
    elseif num < 0 then
      player.room:askToDiscard(player, {
        min_num = -num,
        max_num = -num,
        include_equip = false,
        skill_name = wuyiz.name,
        cancelable = false,
      })
    end
  end,
})

return wuyiz
