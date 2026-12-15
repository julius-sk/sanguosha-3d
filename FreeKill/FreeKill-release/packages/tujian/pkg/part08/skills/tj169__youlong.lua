-- General: 卧龙&凤雏 (tj169__wolongfengchu)
-- Skill: 游龙 (tj169__youlong)
-- adapted from ol/pkg/qifu/skills/youlong.lua

local youlong = fk.CreateSkill{
  name = "tj169__youlong",
  tags = { Skill.Switch },
  max_branches_use_time = function(self, player)
    -- 鸾凤 removes the "once per turn each" limit
    if player:getMark("tj169__youlong_unlimited") > 0 then return nil end
    return {
      ["yang"] = { [Player.HistoryTurn] = 1 },
      ["yin"] = { [Player.HistoryTurn] = 1 },
    }
  end,
}

-- 响应时机可用的牌名。不直接用 getViewAsCardNames：服务器端询问【无懈可击】时没有当前请求（current_request_handler 为空），它会报错
local function respNames(player, skill_name, all_names, ban)
  if ClientInstance and ClientInstance.current_request_handler then
    return player:getViewAsCardNames(skill_name, all_names, nil, ban)
  end
  if Fk.currentResponsePattern == nil then return {} end
  local exp = Exppattern:Parse(Fk.currentResponsePattern)
  return table.filter(all_names, function(name)
    if ban and table.contains(ban, name) then return false end
    local c = Fk:cloneCard(name)
    c.skillName = skill_name
    return exp:match(c) and not player:prohibitUse(c)
  end)
end

Fk:loadTranslationTable{
  ["tj169__youlong"] = "游龙",
  [":tj169__youlong"] = "转换技，每回合各限一次，你可以①废除一个装备栏，视为使用一张未以此法使用过的普通锦囊牌；②弃置一张非基本牌，视为使用一张未以此法使用过的基本牌。",
  [":tj169__youlong_yang"] = "转换技，每回合各限一次，你可以<font color='#E0DB2F'>①废除一个装备栏，视为使用一张未以此法使用过的普通锦囊牌；</font>②弃置一张非基本牌，视为使用一张未以此法使用过的基本牌。",
  [":tj169__youlong_yin"] = "转换技，每回合各限一次，你可以①废除一个装备栏，视为使用一张未以此法使用过的普通锦囊牌；<font color='#E0DB2F'>②弃置一张非基本牌，视为使用一张未以此法使用过的基本牌。</font>",

  ["@$tj169__youlong"] = "游龙",
  ["#tj169__youlong-choice"] = "游龙：请选择废除一个装备栏",
  ["#tj169__youlong-yang"] = "游龙：你可以废除一个装备栏，视为使用一张未以此法使用过的普通锦囊牌",
  ["#tj169__youlong-yin"] = "游龙：你可以弃置一张非基本牌，视为使用一张未以此法使用过的基本牌",
}

---@param player Player
---@return string @ "yang" | "yin"
local function stateOf(player)
  return player:getSwitchSkillState(youlong.name, false, true)
end

---@param player Player
---@return boolean
local function withinLimit(player)
  return player:getMark("tj169__youlong_unlimited") > 0 or
    youlong:withinBranchTimesLimit(player, stateOf(player), Player.HistoryTurn)
end

---@param player Player
---@return boolean
local function costAvailable(player)
  if stateOf(player) == "yang" then
    return #player:getAvailableEquipSlots() > 0
  else
    return table.find(player:getCardIds("he"), function(id)
      local c = Fk:getCardById(id)
      return c.type ~= Card.TypeBasic and not player:prohibitDiscard(c)
    end) ~= nil
  end
end

---@param player Player
---@return string[], string[] @ usable names, all names
local function getNames(player)
  local all_names = Fk:getAllCardNames(stateOf(player) == "yang" and "t" or "b")
  local names = player:getViewAsCardNames(youlong.name, all_names, {}, player:getTableMark("@$tj169__youlong"))
  return names, all_names
end

youlong:addEffect("viewas", {
  anim_type = "switch",
  pattern = ".",
  prompt = function(self, player, selected_cards, selected)
    return "#tj169__youlong-"..stateOf(player)
  end,
  interaction = function(self, player)
    local names, all_names = getNames(player)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  filter_pattern = function(self, player, card_name, selected)
    local n = stateOf(player) == "yin" and 1 or 0
    return {
      min_num = n,
      max_num = n,
      pattern = n == 1 and ".|.|.|.|.|^basic" or "",
      subcards = {},
    }
  end,
  card_filter = function(self, player, to_select, selected)
    if stateOf(player) == "yang" then return false end
    local card = Fk:getCardById(to_select)
    return #selected == 0 and card.type ~= Card.TypeBasic and not player:prohibitDiscard(card)
  end,
  view_as = function(self, player, cards)
    local name = self.interaction.data
    if not name or not Fk.all_card_types[name] then return end
    local card = Fk:cloneCard(name, nil, nil, youlong.name)
    if stateOf(player) == "yin" then
      if #cards ~= 1 then return end
      card:addFakeSubcards(cards)
    elseif #cards ~= 0 then
      return
    end
    return card
  end,
  history_branch = function(self, player, data)
    return stateOf(player)
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:addTableMark(player, "@$tj169__youlong", use.card.name)
    if #use.card.fake_subcards > 0 then
      -- yin: discard the chosen non-basic card
      room:throwCard(use.card.fake_subcards, youlong.name, player, player)
    else
      -- yang: abort an equip slot
      local slots = player:getAvailableEquipSlots()
      if #slots == 0 then return end
      local choice = room:askToChoice(player, {
        choices = slots,
        skill_name = youlong.name,
        prompt = "#tj169__youlong-choice",
      })
      room:abortPlayerArea(player, choice)
    end
  end,
  enabled_at_play = function(self, player)
    return withinLimit(player) and costAvailable(player)
  end,
  enabled_at_response = function(self, player, response)
    if response or not withinLimit(player) or not costAvailable(player) then return end
    local all_names = Fk:getAllCardNames(stateOf(player) == "yang" and "t" or "b")
    return #respNames(player, youlong.name, all_names, player:getTableMark("@$tj169__youlong")) > 0
  end,
  enabled_at_nullification = function(self, player, data)
    return stateOf(player) == "yang" and withinLimit(player) and costAvailable(player) and
      not table.contains(player:getTableMark("@$tj169__youlong"), "nullification")
  end,
})

youlong:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@$tj169__youlong", 0)
end)

-- AI：出牌阶段逐个牌名估值。阳（废除装备栏）门槛高，只为强力锦囊；阴弃最不值钱的非基本牌。
-- 废除装备栏时先废空栏（宝物>进攻马>防御马>武器>防具）。响应交给引擎默认方案。
youlong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(p)
    if not (spec and spec.choices) then return nil end
    local yang = p:getSwitchSkillState(self.skill_name, false, true) == "yang"
    local cost_id
    if not yang then
      local ids = table.filter(p:getCardIds("he"), function(id)
        local c = Fk:getCardById(id)
        return c.type ~= Card.TypeBasic and not p:prohibitDiscard(c)
      end)
      if #ids == 0 then return nil end
      ai:sortCards(ids, "keep_value")
      cost_id = ids[1]
    end
    local best, best_v = nil, yang and 150 or 50
    for _, name in ipairs(spec.choices) do
      if name ~= "jink" and name ~= "nullification" and name ~= "collateral" then
        ai.handler:update("Interaction", "1", "update", name)
        if cost_id then ai:selectCard(cost_id, true) end
        local card = ai:getSelectedCard()
        if card then
          local cands = card.skill:getMinTargetNum(p) == 0 and { {} } or {}
          for _, t in ipairs(ai:getEnabledTargets()) do table.insert(cands, { t }) end
          for _, t in ipairs(cands) do
            local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
              logic:useCard { from = p, tos = #t > 0 and t or { p }, card = card }
            end)
            if ok and v > best_v then best, best_v = { cost_id and { cost_id } or {}, t, name }, v end
          end
        end
        ai:unSelectAllTargets()
        if cost_id then ai:selectCard(cost_id, false) end
      end
    end
    return best, best_v
  end,
})
youlong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, p = ai.data[1], ai.player
    local order = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot, Player.WeaponSlot, Player.ArmorSlot }
    for pass = 1, 2 do
      for _, s in ipairs(order) do
        if table.contains(choices, s) and
          (pass == 2 or #p:getEquipments(Util.convertSubtypeAndEquipSlot(s)) == 0) then
          return { s }, 1
        end
      end
    end
    return { choices[1] }, 0
  end,
})

return youlong
