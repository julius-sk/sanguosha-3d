
local longnu = fk.CreateSkill {
  name = "ofl__longnu",
  tags = { Skill.Compulsory, Skill.Switch },
}

Fk:loadTranslationTable{
  ["ofl__longnu"] = "龙怒",
  [":ofl__longnu"] = "转换技，锁定技，出牌阶段开始时，阳：你摸一张牌并失去1点体力，此阶段你手牌中的红色牌视为无距离次数限制的火【杀】；"..
  "阴：你摸一张牌并减1点体力上限，此阶段你手牌中的锦囊牌视为无距离次数限制的雷【杀】。",

  ["$ofl__longnu1"] = "怒伤心肝也阻止不了这复仇之火！",
  ["$ofl__longnu2"] = "灼艾分痛失，虽万劫亦杀之！",
}

longnu:addEffect(fk.EventPhaseStart, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(longnu.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(longnu.name, true) == fk.SwitchYang then
      player:drawCards(1, longnu.name)
      if player.dead then return end
      room:loseHp(player, 1, longnu.name)
      if player.dead then return end
      room:setPlayerMark(player, "ofl__longnu-phase", "yang")
    else
      player:drawCards(1, longnu.name)
      if player.dead then return end
      room:changeMaxHp(player, -1)
      if player.dead then return end
      room:setPlayerMark(player, "ofl__longnu-phase", "yin")
    end
  end,
})

longnu:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, to_select, player)
    if player:hasSkill(longnu.name) and player.phase == Player.Play and
      table.contains(player:getCardIds("h"), to_select.id) then
      if player:getMark("ofl__longnu-phase") == "yang" then
        return to_select.color == Card.Red
      elseif player:getMark("ofl__longnu-phase") == "yin" then
        return to_select.type == Card.TypeTrick
      end
    end
  end,
  view_as = function(self, player, to_select)
    local card
    if player:getMark("ofl__longnu-phase") == "yang" then
      card = Fk:cloneCard("fire__slash", to_select.suit, to_select.number)
    elseif player:getMark("ofl__longnu-phase") == "yin" then
      card = Fk:cloneCard("thunder__slash", to_select.suit, to_select.number)
    end
    card.skillName = longnu.name
    return card
  end,
})

longnu:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return player:getMark("ofl__longnu-phase") ~= 0 and card and
      table.contains(card.skillNames, longnu.name)
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return player:getMark("ofl__longnu-phase") ~= 0 and card and
      table.contains(card.skillNames, longnu.name)
  end,
})

return longnu
