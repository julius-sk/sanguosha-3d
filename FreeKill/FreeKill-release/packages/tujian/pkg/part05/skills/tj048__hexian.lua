-- General: 谋嵇康 (tj048__moujikang) / Skill: 和弦
-- 原创实现。声调表见 pkg/part05/hexian_tones.lua（由 docs/design-notes-jikang-chenshou.md 生成）。判断：
--   * 声调按牌的中文牌名（Fk:translate(trueName)）查表，查不到整名就按尾字查，再查不到不记录；
--     大小王等被视为其他牌的牌按当前（视为的）牌名算；
--   * 一次失去多张手牌时逐张记录、逐张判断；
--   * ①空余装备栏：未被废除且没有装备的栏；从牌堆找该副类别的装备牌放入，找不到则换一个空栏，都找不到则不放但仍失去体力。
local hexian = fk.CreateSkill {
  name = "tj048__hexian",
}

local tones = require "packages.tujian.pkg.part05.hexian_tones"

Fk:loadTranslationTable{
  ["tj048__hexian"] = "和弦",
  [":tj048__hexian"] = "你失去一张手牌时，记录此牌牌名的尾字声调（只记录最近三次）。当记录的三个尾字声调\"协和\"（完全相同）/\"不协和\"（完全不同），你移除记录的尾字声调并从牌堆摸三张牌/选择执行一项： ①令一名角色从牌堆将一张其随机一个空余装备栏对应副类别的装备牌置于其中并失去一点体力；②令一名其他角色随机弃置一张装备牌并回复一点体力；③移动场上一张牌。",

  ["@tj048__hexian"] = "和弦",
  ["tj048__hexian_equip"] = "令一名角色装备牌堆中的装备并失去1点体力",
  ["tj048__hexian_throw"] = "令一名其他角色随机弃置一张装备牌并回复1点体力",
  ["tj048__hexian_move"] = "移动场上一张牌",
  ["#tj048__hexian-equip"] = "和弦：选择一名有空余装备栏的角色",
  ["#tj048__hexian-throw"] = "和弦：选择一名装备区有牌的其他角色",
  ["#tj048__hexian_harmony"] = "%from 的“和弦”协和",
  ["#tj048__hexian_dissonance"] = "%from 的“和弦”不协和",
}

local function toneOf(card)
  local zh = Fk:translate(card.trueName, "zh_CN")
  local t = tones.names[zh]
  if t then return t end
  local last = zh:match("[%z\1-\127\194-\244][\128-\191]*$")
  return last and tones.chars[last] or nil
end

local SLOT_SUB = {
  [Player.WeaponSlot] = Card.SubtypeWeapon,
  [Player.ArmorSlot] = Card.SubtypeArmor,
  [Player.OffensiveRideSlot] = Card.SubtypeOffensiveRide,
  [Player.DefensiveRideSlot] = Card.SubtypeDefensiveRide,
  [Player.TreasureSlot] = Card.SubtypeTreasure,
}

local function emptySlots(p)
  return table.filter(p:getAvailableEquipSlots(), function(slot)
    local sub = SLOT_SUB[slot]
    return sub and #p:getEquipments(sub) == 0
  end)
end

local function doEquip(room, player, to)
  local slots = emptySlots(to)
  table.shuffle(slots)
  for _, slot in ipairs(slots) do
    local sub = SLOT_SUB[slot]
    local cands = table.filter(room.draw_pile, function(id)
      local c = Fk:getCardById(id)
      return c.sub_type == sub and to:canMoveCardIntoEquip(id, false)
    end)
    if #cands > 0 then
      room:moveCardIntoEquip(to, table.random(cands), hexian.name, false, player)
      break
    end
  end
  if not to.dead then room:loseHp(to, 1, hexian.name) end
end

local function dissonance(room, player)
  local choices = {}
  if table.find(room.alive_players, function(p) return #emptySlots(p) > 0 end) then
    table.insert(choices, "tj048__hexian_equip")
  end
  if table.find(room:getOtherPlayers(player, false), function(p) return #p:getCardIds("e") > 0 end) then
    table.insert(choices, "tj048__hexian_throw")
  end
  if #room:canMoveCardInBoard() > 0 then
    table.insert(choices, "tj048__hexian_move")
  end
  if #choices == 0 then return end
  local choice = room:askToChoice(player, { choices = choices, skill_name = hexian.name })
  if choice == "tj048__hexian_equip" then
    local to = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return #emptySlots(p) > 0 end),
      min_num = 1, max_num = 1, skill_name = hexian.name, prompt = "#tj048__hexian-equip", cancelable = false,
    })[1]
    if to then doEquip(room, player, to) end
  elseif choice == "tj048__hexian_throw" then
    local to = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return #p:getCardIds("e") > 0 end),
      min_num = 1, max_num = 1, skill_name = hexian.name, prompt = "#tj048__hexian-throw", cancelable = false,
    })[1]
    if to then
      local ids = table.filter(to:getCardIds("e"), function(id) return not to:prohibitDiscard(id) end)
      if #ids > 0 then room:throwCard(table.random(ids), hexian.name, to, to) end
      if not to.dead and to:isWounded() then
        room:recover{ who = to, num = 1, recoverBy = player, skillName = hexian.name }
      end
    end
  else
    local tos = room:askToChooseToMoveCardInBoard(player, { skill_name = hexian.name, cancelable = false })
    if #tos == 2 then
      room:askToMoveCardInBoard(player, { target_one = tos[1], target_two = tos[2], skill_name = hexian.name })
    end
  end
end

hexian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(hexian.name) then return false end
    local list = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            local t = toneOf(Fk:getCardById(info.cardId))
            if t then table.insert(list, t) end
          end
        end
      end
    end
    if #list > 0 then
      event:setCostData(self, { list = list })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, t in ipairs(event:getCostData(self).list) do
      if player.dead then return end
      local rec = player:getTableMark("@tj048__hexian")
      rec = table.simpleClone(rec)
      table.insert(rec, t)
      while #rec > 3 do table.remove(rec, 1) end
      room:setPlayerMark(player, "@tj048__hexian", rec)
      if #rec == 3 then
        if rec[1] == rec[2] and rec[2] == rec[3] then
          room:setPlayerMark(player, "@tj048__hexian", 0)
          room:sendLog{ type = "#tj048__hexian_harmony", from = player.id }
          player:drawCards(3, hexian.name)
        elseif rec[1] ~= rec[2] and rec[2] ~= rec[3] and rec[1] ~= rec[3] then
          room:setPlayerMark(player, "@tj048__hexian", 0)
          room:sendLog{ type = "#tj048__hexian_dissonance", from = player.id }
          dissonance(room, player)
        end
      end
    end
  end,
})

hexian:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@tj048__hexian", 0)
end)

-- AI（锁定技的内部选择）：不协和时，有受伤且有装备的友方就选②给其回血；敌方有空装备栏就选①令其失去体力；否则移动场上牌
hexian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if table.contains(choices, "tj048__hexian_throw") and table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isFriend(p) and p:isWounded() and #p:getCardIds("e") > 0
    end) then
      return { "tj048__hexian_throw" }, 1
    end
    if table.contains(choices, "tj048__hexian_equip") and table.find(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and #emptySlots(p) > 0
    end) then
      return { "tj048__hexian_equip" }, 1
    end
    if table.contains(choices, "tj048__hexian_move") then return { "tj048__hexian_move" }, 1 end
    return { choices[1] }, 0
  end,
})

-- AI：①选敌人失去体力；②选友方回血（没有就选掉装备损失最大的敌人）
hexian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local equip = (ai.data[2] or ""):find("equip") ~= nil
    local best, best_v
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        if equip then
          logic:loseHp(p, 1, self.skill_name)
        else
          logic:throwCard({ p:getCardIds("e")[1] }, self.skill_name, p, p)
          if p:isWounded() then logic:recover { who = p, num = 1, recoverBy = ai.player, skillName = self.skill_name } end
        end
      end)
      if not best_v or v > best_v then best, best_v = p, v end
    end
    if not best then return nil end
    return { best }, best_v
  end,
})

return hexian
