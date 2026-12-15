local jipao = fk.CreateSkill {
  name = "horse__jipao",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["horse__jipao"] = "疾跑",
  [":horse__jipao"] = "变身技（1/5），当你造成或受到伤害时，获得1点速度；当你死亡时，若有至少3点速度，"..
  "你可以将一张<a href=':horsewhip'>【马鞭】</a>置入一名角色的装备区。",

  ["@ofl_speed"] = "速度",
  ["#horse__jipao-choose"] = "疾跑：你可以将一张【马鞭】置入一名角色装备区",
}

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jipao.name) and
      player:getMark("@ofl_speed") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl_speed", 1)
  end,
}
jipao:addEffect(fk.DamageCaused, spec)
jipao:addEffect(fk.DamageInflicted, spec)

local horsewhips = {
  { "horsewhip", Card.Heart, 13 },
  { "horsewhip", Card.Heart, 13 },
  { "horsewhip", Card.Heart, 13 },
  { "horsewhip", Card.Heart, 13 },
  { "horsewhip", Card.Heart, 13 },
  { "horsewhip", Card.Heart, 13 },
}

jipao:addEffect(fk.Death, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jipao.name, false, true) and
      player:getMark("@ofl_speed") >= 3 and
      table.find(player.room.alive_players, function (p)
        return p:hasEmptyEquipSlot(Card.SubtypeTreasure)
      end) and
      (table.contains(Fk.generals[player.general]:getSkillNameList(), jipao.name) or
      (player.deputyGeneral ~= "" and table.contains(Fk.generals[player.deputyGeneral]:getSkillNameList(), jipao.name))) and
      table.find(player.room:prepareDeriveCards(horsewhips, jipao.name), function (id)
        return player.room:getCardArea(id) == Card.Void
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
        return p:hasEmptyEquipSlot(Card.SubtypeTreasure)
      end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = jipao.name,
      prompt = "#horse__jipao-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local skills = Fk.generals[player.general]:getSkillNameList()
    if table.contains(skills, jipao.name) then
      room:addTableMarkIfNeed(to, "@horsewhip", skills[1])
    end
    if player.deputyGeneral ~= "" then
      skills = Fk.generals[player.deputyGeneral]:getSkillNameList()
      if table.contains(skills, jipao.name) then
        room:addTableMarkIfNeed(to, "@horsewhip", skills[1])
      end
    end
    local cards = table.filter(room:prepareDeriveCards(horsewhips, jipao.name), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    local card = room:tableRandomPick(cards)
    room:setCardMark(Fk:getCardById(card), MarkEnum.DestructOutMyEquip, 1)
    room:moveCardIntoEquip(to, card, jipao.name, false, player)
  end,
})

jipao:addAcquireEffect(function (self, player, is_start)
  player.room:setPlayerMark(player, "@ofl_speed", 1)
end)

jipao:addLoseEffect(function (self, player, is_start)
  player.room:setPlayerMark(player, "@ofl_speed", 0)
end)

return jipao
