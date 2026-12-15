
local shiyu = fk.CreateSkill {
  name = "shiyu",
}

Fk:loadTranslationTable {
  ["shiyu"] = "饰愚",
  [":shiyu"] = "弃牌阶段开始时，若你本回合使用牌的数量小于你的体力值，你可以弃置一张手牌并令一名角色获得<a href='shiyu_xiangle'>“享乐”标记</a>。",

  ["shiyu_xiangle"] = "#\"<b>“享乐”标记</b>\"：当你成为一名角色使用【杀】的目标后，除非该角色弃置一张基本牌，否则此【杀】对你无效。"..
  "此【杀】结算结束后，你移除此标记。",

  ["#shiyu-choose"] = "饰愚：你可以弃置一张手牌，令一名角色获得“享乐”标记",
  ["@@shiyu"] = "享乐",

  ["$shiyu1"] = "",
  ["$shiyu2"] = "",
}

shiyu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiyu.name) and player.phase == Player.Discard and
      not player:isKongcheng() and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, player.hp, function (e)
        return e.data.from == player
      end, Player.HistoryTurn) < player.hp
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      pattern = ".|.|.|hand",
      skill_name = shiyu.name,
      prompt = "#shiyu-choose",
      cancelable = true,
      will_throw = true,
    })
    if #to > 0 and #card > 0 then
      event:setCostData(self, { tos = to, cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, shiyu.name, player, player)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      room:setPlayerMark(to, "@@shiyu", 1)
    end
  end,
})

shiyu:addEffect(fk.TargetConfirmed, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@shiyu") > 0 and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.shiyu = data.extra_data.shiyu or {}
    table.insert(data.extra_data.shiyu, player)
    if data.from.dead or #room:askToDiscard(data.from, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = "xiangle",
      cancelable = true,
      pattern = ".|.|.|.|.|basic",
      prompt = "#xiangle-discard:"..player.id,
    }) == 0 then
      data:setNullified(player)
    end
  end,
})

shiyu:addEffect(fk.CardUseFinished, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return table.contains((data.extra_data or {}).shiyu or {}, player)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@shiyu", 0)
  end,
})

return shiyu
