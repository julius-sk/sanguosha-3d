
local gongqi = fk.CreateSkill({
  name = "mini_mou__gongqi",
})

Fk:loadTranslationTable{
  ["mini_mou__gongqi"] = "弓骑",
  [":mini_mou__gongqi"] = "你的攻击范围+4；出牌阶段开始时，你摸一张牌，然后可以弃置一张牌，若如此做，"..
  "此阶段你使用的牌其他角色只能使用或打出与你弃置牌颜色相同的手牌或虚拟牌响应。",

  ["#mini_mou__gongqi-discard"] = "弓骑：你可以弃一张牌，此阶段其他角色只能用同色手牌或虚拟牌响应你的牌",
  ["@mini_mou__gongqi-phase"] = "弓骑",

  ["$mini_mou__gongqi1"] = "纵汝欲逃，亦难躲此箭。",
  ["$mini_mou__gongqi2"] = "弓箭迅疾，使敌避无可避。",
}

gongqi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gongqi.name) and player.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, gongqi.name)
    if not player:hasSkill(gongqi.name) or player:isNude() then return end
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = gongqi.name,
      prompt = "#mini_mou__gongqi-discard",
      cancelable = true,
      skip = true,
    })
    if #card == 0 then return end
    room:setPlayerMark(player, "@mini_mou__gongqi-phase", Fk:getCardById(card[1]):getColorString())
    room:throwCard(card, gongqi.name, player, player)
  end,
})

gongqi:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    return data.eventData and data.eventData.from == player and
      player:getMark("@mini_mou__gongqi-phase") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if not data.afterRequest then
      room:setBanner("mini_mou__gongqi_user", player.id)
    else
      room:setBanner("mini_mou__gongqi_user", 0)
    end
  end,
})

gongqi:addEffect("atkrange", {
  correct_func = function(self, from, to)
    if from:hasSkill(gongqi.name) then
      return 4
    end
  end,
})

gongqi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local room = Fk:currentRoom()
    local user = room:getBanner("mini_mou__gongqi_user")
    if user and player.id ~= user then
      user = room:getPlayerById(user)
      local colorStr = user:getMark("@mini_mou__gongqi-phase")
      if colorStr == 0 then
        return false
      end
      return table.find(Card:getIdList(card), function (id)
        return Fk:getCardById(id):getColorString() ~= colorStr or room:getCardArea(id) ~= Card.PlayerHand
      end)
    end
  end,
  prohibit_response = function(self, player, card)
    local room = Fk:currentRoom()
    local user = room:getBanner("mini_mou__gongqi_user")
    if user and player.id ~= user then
      user = room:getPlayerById(user)
      local colorStr = user:getMark("@mini_mou__gongqi-phase")
      if colorStr == 0 then
        return false
      end
      return table.find(Card:getIdList(card), function (id)
        return Fk:getCardById(id):getColorString() ~= colorStr or room:getCardArea(id) ~= Card.PlayerHand
      end)
    end
  end,
})

return gongqi
