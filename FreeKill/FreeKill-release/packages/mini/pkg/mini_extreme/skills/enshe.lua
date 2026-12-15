local enshe = fk.CreateSkill{
  name = "mini__enshe",
}

Fk:loadTranslationTable{
  ["mini__enshe"] = "恩赦",
  [":mini__enshe"] = "你的<a href='zhuluPindian'>逐鹿</a>点数+X（X为因此技能被你获得过牌的角色数）。" ..
  "每轮每名角色限一次，当你对一名角色造成伤害时，你可以防止此伤害，并获得其所有点数最大的手牌，然后其不能使用这些类别的牌直到其下回合开始。",

  ["#mini__enshe-invoke"] = "恩赦：防止对 %dest 造成的伤害，获得其点数最大的手牌",
  ["@[cardtypes]mini__enshe_prohibit"] = "恩赦 禁用",

  ["$mini__enshe1"] = "陟罚与否，朕自有圣裁。",
  ["$mini__enshe2"] = "卿之罪有失国体，岂能因前功而赦之？",
}

enshe:addEffect(fk.PindianCardsDisplayed, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(enshe.name) and player:getMark(enshe.name) ~= 0 and data.subType == "zhulu" then
      if player == data.from then
        return data.fromCard
      elseif data.results[player] then
        return data.results[player].toCard
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:changePindianNumber(data, player, #player:getMark(enshe.name), enshe.name)
  end,
})

enshe:addEffect(fk.DamageCaused, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player == target and player:hasSkill(enshe.name) and
      not table.contains(player:getTableMark("mini__enshe-round"), data.to)
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = enshe.name,
      prompt = "#mini__enshe-invoke::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local to = data.to
    local room = player.room
    room:addTableMark(player, "mini__enshe-round", to)
    data:preventDamage()
    if to ~= player then
      room:addTableMarkIfNeed(player, enshe.name, to)
      local cards = {}
      local num = -1
      local types = {}
      for _, id in ipairs(to:getCardIds("h")) do
        local card = Fk:getCardById(id)
        if card.number >= num then
          if card.number > num then
            num = card.number
            cards = {}
            types = {}
          end
          table.insert(cards, id)
          table.insertIfNeed(types, card.type)
        end
      end
      room:obtainCard(player, cards, false, fk.ReasonPrey, player, enshe.name)
      if #types > 0 and not to.dead then
        room:setPlayerMark(to, "@[cardtypes]mini__enshe_prohibit", types)
      end
    end
  end
})

enshe:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@[cardtypes]mini__enshe_prohibit", 0)
  end
})

enshe:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@[cardtypes]mini__enshe_prohibit") ~= 0 then
      return table.contains(player:getMark("@[cardtypes]mini__enshe_prohibit"), card.type)
    end
  end
})

return enshe
