local jueyan = fk.CreateSkill {
  name = "mini__jueyan",
  related_skills = { "lianying" },
}

Fk:loadTranslationTable{
  ["mini__jueyan"] = "决堰",
  [":mini__jueyan"] = "出牌阶段限一次，你可以废除你装备区里的一种装备栏，然后执行对应的一项：<br>"..
  "武器栏，本阶段你可以多使用三张【杀】；<br>"..
  "防具栏，摸三张牌，本回合手牌上限+3；<br>"..
  "坐骑栏，本回合获得〖连营〗，且使用牌无距离限制。",

  ["$mini__jueyan1"] = "毁破堤堰，以阻晋军！",
  ["$mini__jueyan2"] = "反行其道，扰敌行路！",
}

jueyan:addEffect("active", {
  can_use = function (self, player)
    return #player:getAvailableEquipSlots() > 0 and player:usedSkillTimes(jueyan.name, Player.HistoryPhase) == 0
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local choices = {}
    for _, slot in ipairs(player:getAvailableEquipSlots()) do
      if slot == Player.OffensiveRideSlot or slot == Player.DefensiveRideSlot then
        table.insertIfNeed(choices, "RideSlot")
      else
        table.insert(choices, slot)
      end
    end
    if #choices == 0 then return end
    return UI.ComboBox {choices = choices}
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    local tempChoice = { choice }
    if choice == "RideSlot" then
      tempChoice = { Player.OffensiveRideSlot, Player.DefensiveRideSlot }
    end

    local slots = {}
    table.forEach(tempChoice, function(slot)
      local subtype = Util.convertSubtypeAndEquipSlot(slot)
      table.insertTable(slots, player:getAvailableEquipSlots(subtype))
    end)
    room:abortPlayerArea(player, slots)
    if player.dead then return end
    if choice == "WeaponSlot" then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", 3)
    elseif choice == "ArmorSlot" then
      room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 3)
      player:drawCards(3, jueyan.name)
    elseif choice ~= "TreasureSlot" then
      if not player:hasSkill("lianying", true) then
        room:handleAddLoseSkills(player, "lianying", nil, true, false)
        room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
          room:handleAddLoseSkills(player, "-lianying", nil, true, false)
        end)
      end
      room:addPlayerMark(player, "mini__jueyan_distance-turn")
    end
  end,
})

jueyan:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and player:getMark("mini__jueyan_distance-turn") > 0
  end,
})

return jueyan
