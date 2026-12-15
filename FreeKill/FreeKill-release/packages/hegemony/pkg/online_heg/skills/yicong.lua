
local yicong = fk.CreateSkill {
  name = "ol_heg__yicong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol_heg__yicong"] = "义从",
  [":ol_heg__yicong"] = "锁定技，若你的体力值：大于2，你计算与其他角色的距离-1，你于回合内视为处于“鏖战”；"..
  "小于等于2，其他角色计算与你的距离+1，其他角色于你的回合内视为处于“鏖战”。",

  ["$ol_heg__yicong1"] = "",
  ["$ol_heg__yicong2"] = "",
}

yicong:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if from:hasSkill(yicong.name) and from.hp > 2 then
      n = -1
    end
    if to:hasSkill(yicong.name) and to.hp <= 2 then
      n = n + 1
    end
    return n
  end,
})

local spec = {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasShownSkill(yicong.name) and
      player.room:getCurrent() == player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player.hp > 2 then
      room:handleAddLoseSkills(player, "battle_royal&", nil, false, true)
      if room:getBanner("@[:]BattleRoyalDummy") == nil then
        for _, p in ipairs(room:getOtherPlayers(player, false)) do
          room:handleAddLoseSkills(p, "-battle_royal&", nil, false, true)
        end
      end
    else
      if room:getBanner("@[:]BattleRoyalDummy") == nil then
        room:handleAddLoseSkills(player, "-battle_royal&", nil, false, true)
      end
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        room:handleAddLoseSkills(p, "battle_royal&", nil, false, true)
      end
    end
  end,
}
yicong:addEffect(fk.TurnStart, spec)
yicong:addEffect(fk.HpChanged, spec)
yicong:addEffect(fk.MaxHpChanged, spec)
yicong:addEffect(fk.EventAcquireSkill, spec)
yicong:addEffect(fk.GeneralRevealed, spec)

local spec2 = {
  can_refresh = function (self, event, target, player, data)
    return target == player and not player:hasShownSkill(yicong.name) and
      player.room:getCurrent() == player and player.room:getBanner("@[:]BattleRoyalDummy") == nil
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers(false)) do
      room:handleAddLoseSkills(p, "-battle_royal&", nil, false, true)
    end
  end,
}
yicong:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasShownSkill(yicong.name, true) and
      player.room:getBanner("@[:]BattleRoyalDummy") == nil
  end,
  on_refresh = spec.on_refresh,
})
yicong:addEffect(fk.EventLoseSkill, spec2)
yicong:addEffect(fk.GeneralHidden, spec2)

return yicong
