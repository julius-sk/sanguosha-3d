
local qingjian = fk.CreateSkill({
  name = "os_mou__qingjian",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["os_mou__qingjian"] = "清俭",
  [":os_mou__qingjian"] = "锁定技，当一张牌非因使用而进入弃牌堆后，若你的“清俭”数小于X（X为你的体力值+1，至少为1），" ..
  "你将之置于你的武将牌上，称为“清俭”牌；出牌阶段结束时，你将所有“清俭”牌分配给任意角色。",

  ["#os_mou__qingjian-give"] = "清俭：请将“清俭”牌分配给任意角色",

  ["$os_mou__qingjian1"] = "余财无用，不若分赏军士。",
  ["$os_mou__qingjian2"] = "财恤历战之兵，赏赠同征之将。",
}

qingjian:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(qingjian.name) and #player:getPile(qingjian.name) < math.max(player.hp + 1, 1) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and
          (move.moveReason ~= fk.ReasonUse or not player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)) then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and
        (move.moveReason ~= fk.ReasonUse or not player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)) then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    cards = table.slice(cards, 1, 1 + math.max(player.hp + 1, 1) - #player:getPile(qingjian.name))
    player:addToPile(qingjian.name, cards, true, qingjian.name)
  end,
})

qingjian:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qingjian.name) and player.phase == Player.Play and
      #player:getPile(qingjian.name) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local num = #player:getPile(qingjian.name)
    room:askToYiji(player, {
      targets = room:getAlivePlayers(false),
      cards = player:getPile(qingjian.name),
      skill_name = qingjian.name,
      prompt = "#os_mou__qingjian-give",
      min_num = num,
      max_num = num,
      expand_pile = qingjian.name,
    })
  end,
})

return qingjian
