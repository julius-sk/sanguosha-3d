
local kunwei = fk.CreateSkill{
  name = "os__kunwei",
}

Fk:loadTranslationTable{
  ["os__kunwei"] = "阃卫",
  [":os__kunwei"] = "你使用装备牌时，可以将此牌交给一名其他角色并使用之，称为“卫”。你视为装备“卫”直到“卫”离开装备区。"..
  "当你或拥有“卫”的角色成为非转化、非虚拟的伤害牌的目标后，你可以弃置场上一张“卫”，令此牌对你或其无效，然后你可以令一名角色使用这张牌。",

  ["#os__kunwei-give"] = "阃卫：你可以将%arg交给一名其他角色令其使用，你视为装备此牌",
  ["@@os__kunwei-inarea"] = "卫",
  ["#os__kunwei-choose"] = "阃卫：你可以弃置场上一张“卫”，令此%arg对 %dest 无效",
  ["#os__kunwei-ask"] = "阃卫：你可以令一名角色使用此%arg",
  ["#os__kunwei-use"] = "阃卫：请使用此%arg",

  ["$os__kunwei1"] = "女子且束戎装，随我共赴沙场！",
  ["$os__kunwei2"] = "卸红妆，着铁甲，护我江东！",
}

kunwei:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kunwei.name) and
      data.card.type == Card.TypeEquip and player.room:getCardArea(data.card) == Card.Processing and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#os__kunwei-give:::" .. data.card:toLogString(),
      skill_name = kunwei.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(data.card, Card.PlayerHand, to, fk.ReasonGive, kunwei.name, nil, true, player)
    if #Card:getIdList(data.card) == 1 and
      table.contains(to:getCardIds("h"), data.card.id) then
      local card = Fk:getCardById(data.card.id)
      if to:canUseTo(card, to) then
        room:useCard{
          from = to,
          tos = { to },
          card = card,
        }
        if table.contains(to:getCardIds("e"), card.id) and
          player:hasSkill(kunwei.name, true) then
          room:setCardMark(card, "@@os__kunwei-inarea", player.id)
        end
      end
    end
  end,
})

kunwei:addEffect(fk.TargetConfirmed, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(kunwei.name) and
      data.card.damage_type ~= nil and not data.card:isVirtual() then
      if table.find(target:getCardIds("e"), function (id)
        return Fk:getCardById(id):getMark("@@os__kunwei-inarea") == player.id
      end) then
        return true
      elseif target == player then
        return table.find(player.room:getAlivePlayers(false), function (p)
          return table.find(p:getCardIds("e"), function (id)
            return Fk:getCardById(id):getMark("@@os__kunwei-inarea") == player.id
          end) ~= nil
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return table.find(p:getCardIds("e"), function (id)
        return Fk:getCardById(id):getMark("@@os__kunwei-inarea") == player.id
      end) ~= nil
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = kunwei.name,
      prompt = "#os__kunwei-choose::"..target.id..":"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = table.filter(to:getCardIds("e"), function (id)
      return Fk:getCardById(id):getMark("@@os__kunwei-inarea") == player.id
    end)
    local card = room:askToChooseCard(player, {
      target = to,
      flag = { card_data = { { "@@os__kunwei-inarea", cards } } },
      skill_name = kunwei.name,
    })
    room:throwCard(card, kunwei.name, to, player)
    data:setNullified(target)
    if player.dead then return end
    to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      skill_name = kunwei.name,
      prompt = "#os__kunwei-ask:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      to = to[1]
      room:askToUseRealCard(to, {
        pattern = { data.card.id },
        skill_name = kunwei.name,
        prompt = "#os__kunwei-use:::"..data.card:toLogString(),
        extra_data = {
          bypass_times = true,
          extraUse = true,
          expand_pile = { data.card.id },
        },
        cancelable = false,
      })
    end
  end,
})

kunwei:addEffect("filter", {
  skill_filter = function (self, player)
    local skills = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player then
        for _, card in ipairs(p:getEquipCards()) do  ---@cast card EquipCard
          if card:getMark("@@os__kunwei-inarea") == player.id then
            table.insertTableIfNeed(skills, table.map(card:getEquipSkills(p), function (s)
              return s.name
            end))
          end
        end
      end
    end
    return skills
  end,
})

kunwei:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    local n = 0
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player then
        for _, card in ipairs(p:getEquipCards(Card.SubtypeWeapon)) do  ---@cast card Weapon
          if card:getMark("@@os__kunwei-inarea") == player.id then
            n = math.max(n, card:getAttackRange(p))
          end
        end
      end
    end
    return n
  end,
})

return kunwei
