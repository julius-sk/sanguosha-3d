local jueyan = fk.CreateSkill {
  name = "mobile__jueyan",
  related_skills = { "jizhi" },
}

Fk:loadTranslationTable{
  ["mobile__jueyan"] = "决堰",
  [":mobile__jueyan"] = "出牌阶段限一次，你可以废除一个装备栏并执行对应效果，若为首次发动此技能，执行括号内的额外效果：<br/>"..
  "武器栏，本回合使用【杀】次数+2（本局游戏使用【杀】次数再+1）；<br/>" ..
  "防具栏，摸三张牌且本回合手牌上限+3（本回合改为本局游戏）；<br/>" ..
  "坐骑栏，本回合你使用牌无距离限制（本回合改为本局游戏）；<br/>" ..
  "宝物栏，本回合获得〖集智〗（本回合改为本局游戏）。",

  ["RideSlot"] = "坐骑栏",
  ["#mobile__jueyan"] = "决堰：废除一种装备栏，执行对应效果",

  ["$mobile__jueyan1"] = "上兵伐谋，攻守不在甲兵之间。",
  ["$mobile__jueyan2"] = "敌行虚实之策，难扰吾断水之心！",
}

jueyan:addEffect("active", {
  prompt = "#mobile__jueyan",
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
    return UI.OptionBox {
      options = choices,
      all_options = { "WeaponSlot", "ArmorSlot", "RideSlot", "TreasureSlot" },
      direct_send = true,
    }
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = effect.interaction_data ---@type string
    local tempChoice = { choice }
    local firstUse = player:usedSkillTimes(jueyan.name, Player.HistoryGame) == 1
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
      if firstUse then
        room:addPlayerMark(player, MarkEnum.SlashResidue)
      end
      room:addPlayerMark(player, MarkEnum.SlashResidue .. "-turn", 2)
    elseif choice == "ArmorSlot" then
      player:drawCards(3, jueyan.name)
      room:addPlayerMark(player, firstUse and MarkEnum.AddMaxCards or MarkEnum.AddMaxCardsInTurn, 3)
    elseif choice == "TreasureSlot" then
      if not player:hasSkill("jizhi", true) then
        room:handleAddLoseSkills(player, "jizhi", nil, true, false)
        if not firstUse then
          room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
            room:handleAddLoseSkills(player, "-jizhi", nil, true, false)
          end)
        end
      end
    else
      room:addPlayerMark(player, firstUse and "mobile__jueyan_distance" or "mobile__jueyan_distance-turn")
    end
  end,
})

jueyan:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return
      card and
      (player:getMark("mobile__jueyan_distance") > 0 or player:getMark("mobile__jueyan_distance-turn") > 0)
  end,
})

return jueyan
