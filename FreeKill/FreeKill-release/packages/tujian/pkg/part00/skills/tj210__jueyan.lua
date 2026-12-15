-- General: 陆抗 (tj210__lukang)
-- Skill: 决堰 (tj210__jueyan)
-- adapted from shzl/pkg/thunder/skills/jueyan.lua (GPL-3.0)
local jueyan = fk.CreateSkill {
  name = "tj210__jueyan",
  related_skills = { "jizhi" },
}

Fk:loadTranslationTable{
  ["tj210__jueyan"] = "决堰",
  [":tj210__jueyan"] = "出牌阶段限两次，你可以废除一个装备栏并于本回合获得对应效果：武器栏，使用【杀】的限制次数+3；防具栏，摸三张牌且手牌上限+3；坐骑栏或宝物栏，回复一点体力，本回合获得“集智”，且你使用牌无距离限制。",

  ["#tj210__jueyan"] = "决堰：你可以废除一个装备栏，本回合获得对应效果",
}

jueyan:addEffect("active", {
  prompt = "#tj210__jueyan",
  can_use = function (self, player)
    return #player:getAvailableEquipSlots() > 0 and player:usedSkillTimes(jueyan.name, Player.HistoryPhase) < 2
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local choices = {}
    for _, slot in ipairs(player:getAvailableEquipSlots()) do
      table.insertIfNeed(choices, slot)
    end
    if #choices == 0 then return end
    return UI.ComboBox {choices = choices}
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    if type(choice) ~= "string" or not table.contains(player:getAvailableEquipSlots(), choice) then return end
    -- abort exactly one slot of the chosen kind
    room:abortPlayerArea(player, { choice })
    if player.dead then return end
    if choice == Player.WeaponSlot then
      room:addPlayerMark(player, "tj210__jueyan_slash-turn", 3)
    elseif choice == Player.ArmorSlot then
      player:drawCards(3, jueyan.name)
      if player.dead then return end
      room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 3)
    else
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = jueyan.name,
        }
        if player.dead then return end
      end
      room:addPlayerMark(player, "tj210__jueyan_distance-turn")
      if not player:hasSkill("jizhi", true) then
        room:handleAddLoseSkills(player, "jizhi", nil, true, false)
        local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
        if turn_event then
          turn_event:addCleaner(function()
            room:handleAddLoseSkills(player, "-jizhi", nil, true, false)
          end)
        end
      end
    end
  end,
})

jueyan:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if card and card.trueName == "slash" and scope == Player.HistoryPhase then
      return player:getMark("tj210__jueyan_slash-turn")
    end
  end,
  bypass_distances = function(self, player, skill, card)
    return card and player:getMark("tj210__jueyan_distance-turn") > 0
  end,
})

-- AI：只废除没装着装备的栏（废除是永久的，所以挑代价小的）：防具栏（摸三张）优先；手里有两张以上【杀】时废武器栏；
-- 受伤时废宝物/坐骑栏回血。
jueyan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local player = ai.player
    local slots = player:getAvailableEquipSlots()
    local function free(slot)
      return table.contains(slots, slot) and
        #player:getEquipments(Util.convertSubtypeAndEquipSlot(slot)) == 0
    end
    if free(Player.ArmorSlot) then return { {}, {}, Player.ArmorSlot }, 150 end
    local slashes = #table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end)
    if slashes >= 2 and free(Player.WeaponSlot) then return { {}, {}, Player.WeaponSlot }, 100 end
    if player:isWounded() then
      for _, slot in ipairs({ Player.TreasureSlot, Player.DefensiveRideSlot, Player.OffensiveRideSlot }) do
        if free(slot) then return { {}, {}, slot }, 120 end
      end
    end
  end,
})

return jueyan
