
local kangzhang = fk.CreateSkill {
  name = "kangzhang",
}

Fk:loadTranslationTable{
  ["kangzhang"] = "亢掌",
  [":kangzhang"] = "当你对其他角色造成伤害后，你可以将一张♠手牌当【杀】对该角色使用，或将一张<font color='red'>♥</font>手牌当【桃】对自己使用。",

  ["#kangzhang-invoke"] = "亢掌：将一张♠手牌当【杀】对 %dest 使用，或将一张<font color='red'>♥</font>手牌当【桃】对自己使用",

  ["$kangzhang1"] = "吃我一招，降龙十巴掌！",
  ["$kangzhang2"] = "这一掌，会很疼！",
}

kangzhang:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(kangzhang.name) and
      data.to ~= player and #player:getHandlyIds() > 0 then
      if not data.to.dead and player:canUseTo(Fk:cloneCard("slash", Card.Spade, nil, kangzhang.name), data.to,
        { bypass_distances = true, bypass_times = true }) then
        return true
      end
      if player:isWounded() and player:canUseTo(Fk:cloneCard("peach", Card.Heart, nil, kangzhang.name), player) then
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, id in ipairs(player:getHandlyIds()) do
      if Fk:getCardById(id).suit == Card.Spade and not data.to.dead and
        player:canUseTo(Fk:cloneCard("slash", Card.Spade, nil, kangzhang.name, { id }), data.to,
        { bypass_distances = true, bypass_times = true }) then
        table.insert(ids, id)
      end
      if Fk:getCardById(id).suit == Card.Heart and player:isWounded() and
        player:canUseTo(Fk:cloneCard("peach", Card.Heart, nil, kangzhang.name), player) then
        table.insert(ids, id)
      end
    end
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = kangzhang.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#kangzhang-invoke::"..data.to.id,
      cancelable = true,
      expand_pile = player:getHandlyIds(false),
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local suit = Fk:getCardById(id).suit
    if suit == Card.Spade then
      room:useVirtualCard("slash", { id }, player, data.to, kangzhang.name, true)
    elseif suit == Card.Heart then
      room:useVirtualCard("peach", { id }, player, player, kangzhang.name)
    end
  end,
})

return kangzhang
