-- General: 谋荀彧 (tj015__mouxunyu) / Skill: 势谋 (tj015__shimou)
-- adapted from tenyear/pkg/tenyear_mou/skills/shimou.lua (FreeKill community package, GPL-3.0)
local tj015__shimou = fk.CreateSkill {
  name = "tj015__shimou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj015__shimou"] = "势谋",
  [":tj015__shimou"] = "转换技，游戏开始时可自选状态。每回合限一次，出牌阶段或同势力角色体力值变化为1时，你可以选择一名手牌数为全场①最小②最大的角色，令其将手牌调整至体力上限（至多摸五张）并视为使用一张牌名与唯一目标由你指定的普通锦囊牌。若其以此法摸/弃置牌，此锦囊牌可以多指定一个目标/多结算一次。",

  ["#tj015__shimou-yang"] = "势谋：令一名手牌数全场最少的角色将手牌调整至体力上限，然后视为使用你指定目标的锦囊牌",
  ["#tj015__shimou-yin"] = "势谋：令一名手牌数全场最多的角色将手牌调整至体力上限，然后视为使用你指定目标的锦囊牌",
  ["#tj015__shimou-use"] = "势谋：选择 %dest 视为使用的锦囊牌名",
  ["#tj015__shimou-target"] = "势谋：选择 %dest 视为使用【%arg】的目标，至多%arg2个",
  ["tj015__shimou_active"] = "势谋",
  ["#tj015__shimou-state"] = "势谋：请选择初始状态",
  ["tj015__shimou_yang"] = "阳：手牌数全场最小的角色",
  ["tj015__shimou_yin"] = "阴：手牌数全场最大的角色",
  ["#tj015__shimou-target2"] = "势谋：选择 %dest 视为使用【%arg】的目标",

}

tj015__shimou:addAuxActiveSkill("tj015__shimou_active", {
  card_num = 0,
  card_filter = Util.FalseFunc,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    return UI.CardNameBox { choices = self.tj015__shimou_names }
  end,
  target_filter = Util.FalseFunc,
  target_num = 0,
})

---@param room Room
---@param player ServerPlayer
---@param target ServerPlayer
local function doShimou(room, player, target)
  local skillName = tj015__shimou.name
  local n = target:getHandcardNum() - target.maxHp
  if n < 0 then
    target:drawCards(math.min(5, -n), skillName)
  elseif n > 0 then
    room:askToDiscard(target, {
      min_num = n,
      max_num = n,
      include_equip = false,
      skill_name = skillName,
      cancelable = false,
    })
  end
  if player.dead or target.dead then return end

  local use_extra_data = { bypass_distances = true, bypass_times = true }

  ---@param card Card
  ---@return ServerPlayer[]
  local function getAvailableTargets(card)
    local tos = {}
    if target:prohibitUse(card) then return tos end
    for _, p in ipairs(room.alive_players) do
      if not target:isProhibited(p, card) and card.skill:modTargetFilter(target, p, {}, card, use_extra_data) then
        table.insert(tos, p)
      end
    end
    return tos
  end

  local names = room:getBanner(skillName)
  if type(names) ~= "table" then
    names = table.filter(Fk:getAllCardNames("t"), function(name)
      return not Fk.all_card_types[name].is_passive
    end)
    room:setBanner(skillName, names)
  end
  names = table.filter(names, function(name)
    local card = Fk:cloneCard(name, nil, nil, skillName)
    return #getAvailableTargets(card) > 0
  end)
  if #names == 0 then return end
  local name = names[1]
  local success, dat = room:askToUseActiveSkill(player, {
    skill_name = "tj015__shimou_active",
    prompt = "#tj015__shimou-use::"..target.id,
    cancelable = false,
    extra_data = {
      tj015__shimou_names = names
    }
  })
  if (success and dat) then
    name = dat.interaction
  end
  local card = Fk:cloneCard(name, nil, nil, skillName)
  local card_skill = card:getSkill(target)
  if card_skill:getMinTargetNum(target) > 1 then
    local use = room:askToUseVirtualCard(player, {
      name = card.name,
      skill_name = skillName,
      prompt = "#tj015__shimou-target2::" .. target.id .. ":" .. card.name,
      cancelable = false,
      extra_data = {
        fix_user = target.id,
        bypass_times = true,
        bypass_distances = true,
        extraUse = true
      },
      skip = true
    })
    if use == nil then return end
    local tos = table.simpleClone(use.tos)
    room:useCard(use)
    if n > 0 and not target.dead then
      --默认其他目标都是副目标吧，考虑不了那么多了
      if player:isProhibited(tos[1], card) then return end
      local _tos = {}
      for _, p in ipairs(tos) do
        if p.dead or not card.skill:modTargetFilter(target, p, _tos, card, use_extra_data) then
          return
        end
        table.insert(_tos, p)
      end
      room:useCard({
        from = target,
        tos = tos,
        card = card,
        extraUse = true,
      })
    end
  else
    local num = (n >= 0 and 1 or 2)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = num,
      targets = getAvailableTargets(card),
      skill_name = skillName,
      prompt = "#tj015__shimou-target::" .. target.id .. ":" .. card.name .. ":" .. num,
      cancelable = false,
      no_indicate = true
    })
    if #tos > 0 then
      room:useCard {
        from = target,
        tos = table.simpleClone(tos),
        card = Fk:cloneCard(name, nil, nil, skillName),
        extraUse = true,
      }
      if n > 0 and not target.dead then
        tos = table.filter(tos, function(p)
          return not (p.dead or target:isProhibited(p, card)) and
            card.skill:modTargetFilter(target, p, {}, card, use_extra_data)
        end)
        if #tos > 0 then
          room:useCard({
            from = target,
            tos = tos,
            card = card,
            extraUse = true,
          })
        end
      end
    end
  end
end

tj015__shimou:addEffect("active", {
  anim_type = "switch",
  card_num = 0,
  target_num = 1,
  prompt = function (self, player)
    return "#tj015__shimou-"..player:getSwitchSkillState(tj015__shimou.name, false, true)
  end,
  can_use = function (self, player)
    return player:usedSkillTimes(tj015__shimou.name, Player.HistoryTurn) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      if player:getSwitchSkillState(tj015__shimou.name, false) == fk.SwitchYang then
        return table.every(Fk:currentRoom().alive_players, function (p)
          return p:getHandcardNum() >= to_select:getHandcardNum()
        end)
      else
        return table.every(Fk:currentRoom().alive_players, function (p)
          return p:getHandcardNum() <= to_select:getHandcardNum()
        end)
      end
    end
  end,
  on_use = function(self, room, effect)
    doShimou(room, effect.from, effect.tos[1])
  end,
})

tj015__shimou:addEffect(fk.HpChanged, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj015__shimou.name) and target.kingdom == player.kingdom and
      target.hp == 1 and data.num ~= 0 and not target.dead and
      player:usedSkillTimes(tj015__shimou.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local yang = player:getSwitchSkillState(tj015__shimou.name, false) == fk.SwitchYang
    local targets = table.filter(room.alive_players, function (to)
      return table.every(room.alive_players, function (p)
        if yang then
          return p:getHandcardNum() >= to:getHandcardNum()
        else
          return p:getHandcardNum() <= to:getHandcardNum()
        end
      end)
    end)
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj015__shimou-"..player:getSwitchSkillState(tj015__shimou.name, false, true),
      skill_name = tj015__shimou.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doShimou(player.room, player, event:getCostData(self).tos[1])
  end,
})

tj015__shimou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj015__shimou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tj015__shimou_yang", "tj015__shimou_yin" },
      skill_name = tj015__shimou.name,
      prompt = "#tj015__shimou-state",
    })
    -- the switch mark is 0 for yang, 1 for yin
    room:setPlayerMark(player, MarkEnum.SwithSkillPreName..tj015__shimou.name,
      choice == "tj015__shimou_yin" and fk.SwitchYin or fk.SwitchYang)
  end,
})

-- AI: target a friend who draws (阳) or an enemy who discards (阴); then pick a trick that hurts our enemies:
-- a friendly user snatches/dismantles an enemy, an enemy user duels/dismantles its own teammate.
local function shimouValue(ai, p)
  local d = math.min(5, p.maxHp - p:getHandcardNum())
  return (ai:isFriend(p) and 1 or -1) * 40 * d + 60
end

local function bestShimouTarget(ai)
  local best, best_v = nil, 0
  for _, p in ipairs(ai:getEnabledTargets()) do
    local v = shimouValue(ai, p)
    if v > best_v then best, best_v = p, v end
  end
  return best, best_v
end

tj015__shimou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "tj015__shimou_active" then
      local user = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
      local names = (ai.data[4] or {}).tj015__shimou_names or {}
      if not user then return nil end
      local prefs = ai:isFriend(user) and { "snatch", "dismantlement", "ex_nihilo", "duel", "fire_attack" }
        or { "duel", "dismantlement", "fire_attack" }
      for _, n in ipairs(prefs) do
        if table.contains(names, n) then return { {}, {}, n }, 1 end
      end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local p, v = bestShimouTarget(ai)
    if p then return { {}, { p } }, v end
  end,
})

tj015__shimou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj015__shimou-target") then
      local parts = prompt:split(":")
      local user = ai.room:getPlayerById(tonumber(parts[3] or ""))
      local num = tonumber(parts[5] or "") or 1
      if not (user and Fk.all_card_types[parts[4] or ""]) then return { ai:getEnabledTargets()[1] }, 1 end
      local card = Fk:cloneCard(parts[4])
      local scored = {}
      for _, p in ipairs(ai:getEnabledTargets()) do
        local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
          logic:useCard { from = user, tos = { p }, card = card }
        end)
        table.insert(scored, { p, ok and v or 0 })
      end
      table.sort(scored, function(a, b) return a[2] > b[2] end)
      local res = {}
      for _, s in ipairs(scored) do
        if #res < num and (s[2] > 0 or #res == 0) then table.insert(res, s[1]) end
      end
      return res, 1
    end
    if prompt:startsWith("#tj015__shimou-") then   -- trigger at hp 1: same choice as in the play phase
      local p = bestShimouTarget(ai)
      if p then return { p }, 1 end
    end
    return {}, 0
  end,
})

tj015__shimou:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= tj015__shimou.name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.min_num or 1) + 1), 0
  end,
})

return tj015__shimou
