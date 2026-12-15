
local xianzhen = fk.CreateSkill({
  name = "mini_mou__xianzhen",
})

Fk:loadTranslationTable{
  ["mini_mou__xianzhen"] = "陷阵",
  [":mini_mou__xianzhen"] = "出牌阶段限一次，你可以选择一名其他角色，本阶段你对其使用牌无距离限制。<br>" ..
  "你使用【杀】指定唯一目标后，你可以与此目标拼点，若你赢，则你对其造成1点伤害，然后此【杀】无视防具、不计入次数；"..
  "若其拼点牌为其唯一一张手牌，则此【杀】对其造成伤害时，伤害+1。拼点结束后，若拼点牌中有【杀】，则你获得之。",

  ["#mini_mou__xianzhen-choose"] = "陷阵：选择一名其他角色，本阶段你对其使用牌无距离限制",
  ["@@mini_mou__xianzhen-phase"] = "陷阵",
  ["#mini_mou__xianzhen-pindian"] = "陷阵：你可以与 %dest 拼点并获得拼点牌中的【杀】，若赢则对其造成伤害且此【杀】无视防具、不计次数",

  ["$mini_mou__xianzhen1"] = "陷阵破众，绝无退心！",
  ["$mini_mou__xianzhen2"] = "生不避死，败不可生！",
}

xianzhen:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini_mou__xianzhen-choose",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    room:setPlayerMark(effect.tos[1], "@@mini_mou__xianzhen-phase", effect.from.id)
  end,
})

xianzhen:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and to:getMark("@@mini_mou__xianzhen-phase") == player.id
  end
})

xianzhen:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianzhen.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to) and
      player:canPindian(data.to)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xianzhen.name,
      prompt = "#mini_mou__xianzhen-pindian::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pindian = player:pindian({ data.to }, xianzhen.name)
    if pindian.results[data.to].winner == player then
      if not data.to.dead then
        room:damage{
          from = player,
          to = data.to,
          damage = 1,
          skillName = xianzhen.name,
        }
      end
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event then
        for _, p in ipairs(data.use.tos) do
          p:addQinggangTag(data)
        end
      end
      if not data.use.extraUse then
        data.use.extraUse = true
        player:addCardUseHistory(data.card.trueName, -1)
      end
    end
    if not player.dead then
      local cards = {}
      if pindian.fromCard and pindian.fromCard.trueName == "slash" then
        table.insertTable(cards, Card:getIdList(pindian.fromCard))
      end
      if pindian.results[data.to].toCard and pindian.results[data.to].toCard.trueName == "slash" then
        table.insertTable(cards, Card:getIdList(pindian.results[data.to].toCard))
      end
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player,fk.ReasonJustMove, xianzhen.name, nil, true, player)
      end
    end
  end,
})

xianzhen:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    if player:isKongcheng() then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonPindian and move.skillName == xianzhen.name then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if use_event and use_event.data.card.trueName == "slash" and
      table.contains(use_event.data.tos, player) then
      use_event.data.additionalDamage = (use_event.data.additionalDamage or 0) + 1
    end
  end,
})

return xianzhen
