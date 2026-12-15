
local jixi = fk.CreateSkill {
  name = "ofl_shi__jixi",
}

Fk:loadTranslationTable{
  ["ofl_shi__jixi"] = "急袭",
  [":ofl_shi__jixi"] = "若你拥有技能〖屯田〗，你可以移除一枚“峥嵘”标记，将一张“田”无距离次数限制地使用或打出。",

  ["#ofl_shi__jixi"] = "急袭：移除一枚“峥嵘”标记，使用或打出一张“田”",

  ["$ofl_shi__jixi1"] = "今掩其空虚，破之必矣。",
  ["$ofl_shi__jixi2"] = "存亡之分，在此一举。",
}

jixi:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl_shi__jixi",
  expand_pile = function(self, player)
    return player:getPile("$ofl_shi__dengai_field")
    end,
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 and table.contains(player:getPile("$ofl_shi__dengai_field"), to_select) then
      local card = Fk:getCardById(to_select)
      if Fk.currentResponsePattern == nil then
        return player:canUse(card) and not player:prohibitUse(card)
      else
        return Exppattern:Parse(Fk.currentResponsePattern):match(card)
      end
      end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:getCardById(cards[1])
    local c = Fk:cloneCard(card.name, card.suit, card.number)
    c:addSubcards(cards)
    c.skillName = jixi.name
    return c
  end,
  before_use = function (self, player, use)
    use.extraUse = true
    player.room:removePlayerMark(player, "@ofl_shi__zhengrong", 1)
  end,
  enabled_at_play = function(self, player)
    return player:hasSkill("ofl_shi__tuntian", true) and #player:getPile("$ofl_shi__dengai_field") > 0 and
      player:getMark("@ofl_shi__zhengrong") > 0
  end,
  enabled_at_response = function(self, player, response)
    return player:hasSkill("ofl_shi__tuntian", true) and #player:getPile("$ofl_shi__dengai_field") > 0 and
      player:getMark("@ofl_shi__zhengrong") > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return player:hasSkill("ofl_shi__tuntian", true) and #player:getPile("$ofl_shi__dengai_field") > 0 and
      player:getMark("@ofl_shi__zhengrong") > 0
  end,
})

jixi:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, jixi.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, jixi.name)
  end,
})

return jixi
