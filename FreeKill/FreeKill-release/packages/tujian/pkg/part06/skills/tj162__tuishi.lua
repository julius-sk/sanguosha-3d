-- General: tj162__pengyang (彭羕)  Skill: tj162__tuishi (侻失)
-- original
-- "letter cards" are cards whose number is A/J/Q/K.
local tuishi = fk.CreateSkill{
  name = "tj162__tuishi",
  tags = { Skill.Switch, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj162__tuishi"] = "侻失",
  [":tj162__tuishi"] = "转换技，锁定技，当你使用字母牌时切换阴阳状态，你的字母牌视为 阳：【酒】；阴：【无中生有】，然后你下次使用牌无距离次数限制。",

  ["@@tj162__tuishi"] = "侻失 无限制",
}

local function isLetter(card)
  return card.number == 1 or card.number > 10
end

tuishi:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tuishi.name) and isLetter(data.card)
  end,
  on_use = function(self, event, target, player, data)
    -- the switch state is toggled by the engine when this effect is used
    player:filterHandcards()
    player.room:setPlayerMark(player, "@@tj162__tuishi", 1)
  end,
})

tuishi:addEffect("filter", {
  card_filter = function(self, to_select, player)
    return player:hasSkill(tuishi.name) and isLetter(to_select) and
      table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, to_select)
    local name = player:getSwitchSkillState(tuishi.name) == fk.SwitchYang and "analeptic" or "ex_nihilo"
    local card = Fk:cloneCard(name, to_select.suit, to_select.number)
    card.skillName = tuishi.name
    return card
  end,
})

tuishi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:getMark("@@tj162__tuishi") > 0
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:getMark("@@tj162__tuishi") > 0
  end,
})

tuishi:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj162__tuishi") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    player.room:setPlayerMark(player, "@@tj162__tuishi", 0)
  end,
})

tuishi:addAcquireEffect(function(self, player, is_start)
  player:filterHandcards()
end)

tuishi:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@@tj162__tuishi", 0)
  player:filterHandcards()
end)

return tuishi
