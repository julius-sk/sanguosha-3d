
local occupy_equip = fk.CreateSkill {
  name = "#occupy_equip_skill",
  mode_skill = true,
}

Fk:loadTranslationTable{
  ["occupy_equip"] = "#\"<b>占有装备区</b>\"："..
  "一种特殊动作，当一名角色A占有另一名角色B的装备区时，B角色装备区内的牌改为对A角色生效、对B角色不生效。<br>"..
  "B角色装备区内的牌依然属于B角色，B角色依然可以对自己使用装备牌。<br>"..
  "一名角色的装备区不能被多名角色占有，后占有的角色将替换之前的角色。<br>"..
  "一名角色可以占有多名角色的装备区；自己无法占有自己的装备区。<br>"..
  "当A或B角色死亡时，取消占有。",
  ["@[chara]occupy_equip"] = "被占有",
}

occupy_equip:addEffect(fk.Death, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@[chara]occupy_equip") == target.id or
      target:getMark("@[chara]occupy_equip") == player.id
  end,
  on_refresh = function (self, event, target, player, data)
    if player:getMark("@[chara]occupy_equip") == target.id then
      player.room:setPlayerMark(player, "@[chara]occupy_equip", 0)
    end
    if target:getMark("@[chara]occupy_equip") == player.id then
      player.room:setPlayerMark(target, "@[chara]occupy_equip", 0)
    end
  end,
})

occupy_equip:addEffect("filter", {
  skill_filter = function (self, player)
    local skills = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p:getMark("@[chara]occupy_equip") == player.id then
        for _, card in ipairs(p:getEquipCards()) do
          if card:getEquipSkills(p) then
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

occupy_equip:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    local n = 0
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p:getMark("@[chara]occupy_equip") == player.id then
        for _, weapon in ipairs(p:getEquipCards(Card.SubtypeWeapon)) do
          n = math.max(n, weapon.attack_range)
        end
      end
    end
    return n
  end,
})

occupy_equip:addEffect("invalidity", {
  invalidity_attackrange = function (self, player, card)
    return player:getMark("@[chara]occupy_equip") ~= 0 and
      table.contains(player:getCardIds("e"), card.id)
  end,
  invalidity_func = function (self, from, skill)
    return skill:isEquipmentSkill(from) and
      from:getMark("@[chara]occupy_equip") ~= 0
  end,
})

return occupy_equip
