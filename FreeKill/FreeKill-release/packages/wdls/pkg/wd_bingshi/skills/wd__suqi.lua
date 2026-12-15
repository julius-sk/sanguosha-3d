local wd__suqi = fk.CreateSkill {
  name = "wd__suqi"
}

Fk:loadTranslationTable{
  ['wd__suqi'] = '肃齐',
  ['wd__suqi_choose'] = '肃齐',
  ['#wd__suqi-invoke'] = '肃齐：选择至少两名手牌数相等的其他角色，观看牌堆顶等量牌，然后将这些牌任意交给你或这些角色',
  ['wd__suqi_active'] = '肃齐',
  ['#wd__suqi-give'] = '肃齐：将这些牌任意交给你和目标角色，每名角色至多两张',
  [':wd__suqi'] = '结束阶段，你可以选择至少两名手牌数相等的其他角色，观看牌堆顶的X张牌（X为这些角色的数量），然后将这些牌任意交给你和这些角色，每名角色至多两张。',
}

wd__suqi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player)
    if target == player and player:hasSkill(wd__suqi.name) and player.phase == Player.Finish and #player.room.alive_players > 2 then
      local nums = {}
      for _, p in ipairs(player.room:getOtherPlayers(player)) do
        table.insertIfNeed(nums, p:getHandcardNum())
      end
      return #nums < #player.room.alive_players - 1
    end
  end,
  on_cost = function(self, event, target, player)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "wd__suqi_choose",
      prompt = "#wd__suqi-invoke",
      cancelable = true,
    })
    if success then
      event:setCostData(skill, dat.targets)
      return true
    end
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    room:doIndicate(player.id, event:getCostData(skill))
    local targets = table.map(event:getCostData(skill), function(id) return room:getPlayerById(id) end)
    table.insert(targets, player)
    for _, p in ipairs(targets) do
      room:setPlayerMark(p, "wd__suqi_target-phase", 1)
    end
    local ids = room:getNCards(#event:getCostData(skill))
    local fakemove = {
      toArea = Card.PlayerHand,
      to = player.id,
      moveInfo = table.map(ids, function(id) return {cardId = id, fromArea = Card.Void} end),
      moveReason = fk.ReasonJustMove,
    }
    room:notifyMoveCards({player}, {fakemove})
    for _, id in ipairs(ids) do
      room:setCardMark(Fk:getCardById(id), "wd__suqi", 1)
    end
    while table.find(ids, function(id) return Fk:getCardById(id):getMark("wd__suqi") > 0 end) do
      player.room:askToUseActiveSkill(player, {
        skill_name = "wd__suqi_active",
        prompt = "#wd__suqi-give",
        cancelable = false,
      })
    end
    for _, p in ipairs(targets) do
      room:setPlayerMark(p, "wd__suqi_target-phase", 0)
      room:setPlayerMark(p, "wd__suqi_num-phase", 0)
    end
  end,
})

return wd__suqi
