local qishi = fk.CreateSkill {
  name = "qishi",
}

Fk:loadTranslationTable{
  ["qishi"] = "启事",
  [":qishi"] = "当你的手牌首次于回合内因弃置进入弃牌堆后，你回复1点体力，然后若弃置牌不为装备牌，"..
  "你可以视为使用一张无距离次数限制的同类型牌（延时锦囊牌除外）。",

  ["#qishi-use"] = "启事：你可以视为使用一张同类型牌",

  ["$qishi1"] = "夫用人惟才，岂以亲疏而荐。",
  ["$qishi2"] = "甄拔隐屈，搜访贤才，以足朝堂之用。",
}

qishi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qishi.name) and player.room:getCurrent() == player and
      player:usedSkillTimes(qishi.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = qishi.name,
    }
    if player.dead then return end
    local types = {}
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            if info.beforeCard.type == Card.TypeEquip then
              return
            else
              table.insertIfNeed(types, info.beforeCard:getTypeString()[1])
            end
          end
        end
      end
    end
    if #types == 1 then
      types = types[1]
    elseif #types == 1 then
      types = "bt"
    end
    room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames(types),
      skill_name = qishi.name,
      prompt = "#qishi-use",
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

return qishi