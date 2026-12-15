
local jiucheng = fk.CreateSkill {
  name = "ofl__jiucheng",
}

Fk:loadTranslationTable{
  ["ofl__jiucheng"] = "九乘",
  [":ofl__jiucheng"] = "你可以视为使用一张无距离次数限制的基本牌或普通锦囊牌并摸三张牌，此技能失效直到你使用了九张牌。",

  ["#ofl__jiucheng"] = "九乘：视为使用一张无距离次数限制的基本牌或普通锦囊牌并摸三张牌",
  ["@ofl__jiucheng"] = "九乘",
}

jiucheng:addEffect("viewas", {
  anim_type = "offensive",
  pattern = ".",
  prompt = "#ofl__jiucheng",
  interaction_helper = function (self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(jiucheng.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jiucheng.name
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
    use.extra_data = use.extra_data or {}
    use.extra_data.ofl__jiucheng = player
    player:drawCards(3, jiucheng.name)
    if not player.dead then
      player.room:setPlayerMark(player, "@ofl__jiucheng", 9)
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      #player:getViewAsCardNames(jiucheng.name, Fk:getAllCardNames("bt")) > 0
  end,
  enabled_at_nullification = Util.TrueFunc,
})

jiucheng:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and (data.extra_data or {}).ofl__jiucheng ~= player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@ofl__jiucheng", 1)
  end,
})

jiucheng:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and table.contains(card.skillNames, jiucheng.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, jiucheng.name)
  end,
})

jiucheng:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@ofl__jiucheng") > 0 and skill:getSkeleton().name == jiucheng.name
  end,
})

jiucheng:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl__jiucheng", 0)
end)

return jiucheng
