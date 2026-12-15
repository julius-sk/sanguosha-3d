local qicai = fk.CreateSkill({
  name = "mini_mou__qicai",
})

Fk:loadTranslationTable{
  ["mini_mou__qicai"] = "奇才",
  [":mini_mou__qicai"] = "你使用锦囊牌无距离限制；出牌阶段限一次，你可以选择一名角色，将手牌或弃牌堆中一张装备牌置入其装备区，" ..
  "然后若所选角色不为你，则其获得“奇”标记。有“奇”标记的角色接下来获得的三张普通锦囊牌须交给你。",

  ["#mini_mou__qicai"] = "奇才：选择一名角色，将装备置入其装备区，然后其获得的锦囊牌须交给你",
  ["#mini_mou__qicai-choose"] = "奇才：令 %dest 装备你手牌或弃牌堆里的一张装备牌",
  ["@mini_mou__qicai_target"] = "奇",

  ["$mini_mou__qicai1"] = "依我此计，便可破之。",
  ["$mini_mou__qicai2"] = "以此无用之物，换得锦囊妙计。",
}

qicai:addAuxActiveSkill("#mini_mou__qicai_active", {
  expand_pile = function (self, player)
    local cards = Fk:currentRoom().discard_pile
    return table.filter(cards, function(id)
      return Fk:getCardById(id).type == Card.TypeEquip
    end)
  end,
  can_use = Util.FalseFunc,
  target_num = 0,
  card_num = 1,
  card_filter = function(self, player, to_select, selected)
    if #selected ~= 0 then return false end
    local card = Fk:getCardById(to_select)

    return
      card.type == Card.TypeEquip and
      not table.contains(player:getCardIds("e"), to_select) and
      self.to:canMoveCardIntoEquip(to_select, false)
  end,
})

qicai:addEffect("active", {
  prompt = "#mini_mou__qicai",
  anim_type = "support",
  can_use = function(self, player)
    return player:usedSkillTimes(qicai.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  target_num = 1,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini_mou__qicai_active",
      prompt = "#mini_mou__qicai-choose::" .. target.id,
      extra_data = {
        to = target,
      }
    })
    if success and dat then
      room:moveCardIntoEquip(target, dat.cards, qicai.name)
      if target ~= player and not target.dead then
        room:setPlayerMark(target, "@mini_mou__qicai_target", 3)
        room:setPlayerMark(target, "mini_mou__qicai_source", effect.from.id)
      end
    end
  end,
})

qicai:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return player:hasSkill(qicai.name) and card and card.type == Card.TypeTrick
  end,
})

qicai:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(qicai.name) then return false end
    local room = player.room
    local qicai_pairs = {}
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@mini_mou__qicai_target") > 0 and p:getMark("mini_mou__qicai_source") == player.id then
        qicai_pairs[p.id] = {}
      end
    end
    for _, move in ipairs(data) do
      if move.to ~= nil and qicai_pairs[move.to.id] ~= nil and move.toArea == Card.PlayerHand then
        local to = move.to
        for _, info in ipairs(move.moveInfo) do
          local id = info.cardId
          if room:getCardArea(id) == Card.PlayerHand and room:getCardOwner(id) == to and
          Fk:getCardById(id):isCommonTrick() then
            table.insert(qicai_pairs[move.to.id], id)
          end
        end
      end
    end
    for _, ids in pairs(qicai_pairs) do
      if #ids > 0 then
        event:setCostData(self, qicai_pairs)
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to_get = {}
    for pid, ids in pairs(event:getCostData(self)) do
      if #ids > 0 then
        room:doIndicate(player.id, { pid })
        local to = room:getPlayerById(pid)
        local x = to:getMark("@mini_mou__qicai_target")
        if x < #ids then
          ids = room:tableRandomPick(ids, x)
        end
        if #ids == x then
          room:setPlayerMark(to, "@mini_mou__qicai_target", 0)
          room:setPlayerMark(to, "mini_mou__qicai_source", 0)
        else
          room:removePlayerMark(to, "@mini_mou__qicai_target", #ids)
        end
        table.insertTable(to_get, ids)
      end
    end
    room:moveCardTo(to_get, Card.PlayerHand, player, fk.ReasonGive, qicai.name, nil, false, player)
  end,
})

qicai:addLoseEffect(function (self, player)
  local room = player.room
    room:setPlayerMark(player, qicai.name, 0)
    for _, p in ipairs(room.alive_players) do
      if p:getMark("mini_mou__qicai_source") == player.id then
        room:setPlayerMark(p, "@mini_mou__qicai_target", 0)
        room:setPlayerMark(p, "mini_mou__qicai_source", 0)
      end
    end
end)

return qicai
