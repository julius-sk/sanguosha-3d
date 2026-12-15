-- General: 孙寒华 (tj251__sunhanhua) / Skill: 踏寂 (tj251__taji)
-- original
local taji = fk.CreateSkill {
  name = "tj251__taji",
}

Fk:loadTranslationTable{
  ["tj251__taji"] = "踏寂",
  [":tj251__taji"] = "每名角色的出牌阶段开始时，你可以扣置一张字数为X且该字数本轮未因此法选择过的牌于其武将牌上，其下次使用字数为X的牌时，展示此扣置的牌，该牌无效且你摸一张牌。",

  ["tj251__taji_active"] = "踏寂",
  ["#tj251__taji-invoke"] = "踏寂：你可以将一张牌扣置于 %dest 的武将牌上，其下次使用牌名字数相同的牌时无效且你摸一张牌",
  ["@tj251__taji-round"] = "踏寂",
  ["#tj251__taji_log"] = "%from 的“踏寂”生效，%to 使用的 %arg 无效",
}

taji:addAuxActiveSkill("tj251__taji_active", {
  target_num = 0,
  card_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      not table.contains(player:getTableMark("@tj251__taji-round"), Fk:getCardById(to_select):getNameLength())
  end,
})

taji:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(taji.name) and target.phase == Player.Play and not target.dead and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "tj251__taji_active",
      prompt = "#tj251__taji-invoke::"..target.id,
      cancelable = true,
    })
    if success and dat and #dat.cards > 0 then
      event:setCostData(self, { tos = { target }, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local n = Fk:getCardById(id):getNameLength()
    room:addTableMarkIfNeed(player, "@tj251__taji-round", n)
    -- face-down: only the owner of the skill may look at it
    target:addToPile("tj251__taji", id, false, taji.name, player, { player.id })
    if table.contains(target:getPile("tj251__taji"), id) then
      -- record: { card id, name length, id of the skill owner }
      room:addTableMark(target, "tj251__taji_record", { id, n, player.id })
    end
  end,
})

taji:addEffect(fk.CardUsing, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == nil or data.card == nil then return false end
    local n = data.card:getNameLength()
    return table.find(target:getTableMark("tj251__taji_record"), function (info)
      return info[3] == player.id and info[2] == n and table.contains(target:getPile("tj251__taji"), info[1])
    end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.card:getNameLength()
    local record = target:getTableMark("tj251__taji_record")
    local ids, rest = {}, {}
    for _, info in ipairs(record) do
      if info[3] == player.id and info[2] == n and table.contains(target:getPile("tj251__taji"), info[1]) then
        table.insert(ids, info[1])
      else
        table.insert(rest, info)
      end
    end
    room:setPlayerMark(target, "tj251__taji_record", #rest > 0 and rest or 0)
    if #ids == 0 then return end
    -- reveal the hidden card(s), then put them into the discard pile
    room:moveCards{
      ids = ids,
      from = target,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonPutIntoDiscardPile,
      skillName = taji.name,
      moveVisible = true,
    }
    room:sendLog{
      type = "#tj251__taji_log",
      from = player.id,
      to = { target.id },
      arg = data.card:toLogString(),
      toast = true,
    }
    data.nullified = true
    if not player.dead then
      player:drawCards(1, taji.name)
    end
  end,
})

-- clean stale records when the hidden cards leave the pile for any other reason
taji:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("tj251__taji_record") == 0 then return false end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerSpecial then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local pile = player:getPile("tj251__taji")
    local rest = table.filter(player:getTableMark("tj251__taji_record"), function (info)
      return table.contains(pile, info[1])
    end)
    player.room:setPlayerMark(player, "tj251__taji_record", #rest > 0 and rest or 0)
  end,
})

-- AI: 只对敌人发动，扣置最不值钱的牌；优先字数 1（杀/闪/桃/酒），其次 4、2
taji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj251__taji_active" then return nil end
    local target = ai.room.current
    if not (target and ai:isEnemy(target)) then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    for _, len in ipairs({ 1, 4, 2 }) do
      for _, id in ipairs(cards) do
        if Fk:getCardById(id):getNameLength() == len then return { { id }, {} }, 1 end
      end
    end
  end,
})

return taji
