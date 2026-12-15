local shenmei = fk.CreateSkill{
  name = "shenmei",
}

Fk:loadTranslationTable{
  ["shenmei"] = "神魅",
  [":shenmei"] = "每轮限一次，其他角色的出牌阶段开始时，你可以与其各弃置任意牌，若："..
  "其弃置的牌数小于等于你；你弃置的牌包含<font color='red'>♥</font>或♠；你们为异性；每满足一项，其〖迷朦〗可用次数+1。",

  ["#shenmei-invoke"] = "神魅：你可以与 %dest 各弃置任意牌，令其“迷朦”可用次数增加",
  ["#shenmei-discard"] = "神魅：弃置任意张牌",

  ["$shenmei1"] = "",
  ["$shenmei2"] = "",
}

shenmei:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(shenmei.name) and target.phase == Player.Play and
      player:usedEffectTimes(shenmei.name, Player.HistoryRound) == 0 and not player:isNude() and
      not (target.dead or target:isNude())
  end,
  on_cost  = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shenmei.name,
      prompt = "#shenmei-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    local cardMap = room:askToJointCards(player, {
      players = { player, target },
      min_num = 1,
      max_num = math.huge,
      include_equip = true,
      skill_name = shenmei.name,
      cancelable = false,
      will_throw = true,
      prompt = "#shenmei-discard",
    })

    local moveInfos = {}
    local cards = cardMap[target] or {}
    local x = #cards
    if x > 0 then
      table.insert(moveInfos, {
        ids = cards,
        from = target,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = target,
        skillName = shenmei.name
      })
    end

    cards = cardMap[player] or {}
    if #cards >= x then
      n = n + 1
    end
    if table.find(cards, function(id)
      return Fk:getCardById(id).suit == Card.Heart or Fk:getCardById(id).suit == Card.Spade
    end) then
      n = n + 1
    end

    if #cards > 0 then
      table.insert(moveInfos, {
        ids = cards,
        from = player,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = player,
        skillName = shenmei.name
      })
    end

    if #moveInfos > 0 then
      room:moveCards(table.unpack(moveInfos))
    end

    if player:compareGenderWith(target, true) then
      n = n + 1
    end

    if n > 0 and not target.dead and target:hasSkill("mimeng", true) then
      room:addPlayerMark(target, "mimeng", n)
    end
  end,
})

return shenmei
