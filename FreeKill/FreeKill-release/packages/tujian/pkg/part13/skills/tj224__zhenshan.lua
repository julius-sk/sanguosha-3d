-- General: 全琮 (tj224__quancong) / Skill: 振赡 (tj224__zhenshan)
-- original。每张从你装备区直接进入弃牌堆的牌各结算一次。
-- ①：该牌当【闪电】对你使用（你判定区已有【闪电】或判定区被废除时不能选）；之后防止你受到的下一次伤害（不论【闪电】是否生效）。
-- ②：获得1点护甲；本阶段结束时与手牌数最少的角色（并列时由你选，含你自己时视为不交换）交换手牌；本阶段不能再选②。
-- 不在任何阶段内（如回合开始 / 结束时）选②时，交换手牌在当前回合结束时进行。
local zhenshan = fk.CreateSkill{
  name = "tj224__zhenshan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj224__zhenshan"] = "振赡",
  [":tj224__zhenshan"] = "锁定技，当你装备区里的牌进入弃牌堆后，你选择一项：①将之当做【闪电】对你使用，然后防止你受到的下一次伤害；②获得一点护甲，然后于本阶段结束时与手牌数最少的角色交换手牌且本阶段不能再选择此项。",

  ["#tj224__zhenshan-choice"] = "振赡：%arg 进入了弃牌堆，选择一项",
  ["tj224__zhenshan_lightning"] = "将之当【闪电】对你使用，然后防止你受到的下一次伤害",
  ["tj224__zhenshan_shield"] = "获得1点护甲，本阶段结束时与手牌数最少的角色交换手牌",
  ["@@tj224__zhenshan_prevent"] = "振赡 防伤",
  ["@@tj224__zhenshan_swap"] = "振赡 换牌",
  ["#tj224__zhenshan-swap"] = "振赡：选择一名手牌数最少的角色，与其交换手牌",
  ["#tj224__zhenshan_prevent_log"] = "%from 的〖振赡〗防止了此次伤害",
}

local function canLightning(player, id)
  if player.dead or player:isJudgeAreaSealed() then return false end
  if player:hasDelayedTrick("lightning") then return false end
  local c = Fk:cloneCard("lightning")
  c:addSubcard(id)
  c.skillName = zhenshan.name
  return not player:prohibitUse(c) and not player:isProhibited(player, c)
end

zhenshan:addEffect(fk.AfterCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(zhenshan.name) then return false end
    for _, move in ipairs(data) do
      if move.from == player and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip then return true end
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local ids = {}
    for _, move in ipairs(data) do
      if move.from == player and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip then table.insert(ids, info.cardId) end
        end
      end
    end
    for _, id in ipairs(ids) do
      if not player:hasSkill(zhenshan.name) then break end
      event:setCostData(self, { id = id })
      self:doCost(event, target, player, data)
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).id
    local all = { "tj224__zhenshan_lightning", "tj224__zhenshan_shield" }
    local choices = {}
    if room:getCardArea(id) == Card.DiscardPile and canLightning(player, id) then
      table.insert(choices, all[1])
    end
    if player:getMark("tj224__zhenshan_used-phase") == 0 then
      table.insert(choices, all[2])
    end
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all,
      skill_name = zhenshan.name,
      prompt = "#tj224__zhenshan-choice:::" .. Fk:getCardById(id):toLogString(),
    })
    if choice == all[1] then
      room:useVirtualCard("lightning", { id }, player, player, zhenshan.name)
      if not player.dead then
        room:setPlayerMark(player, "@@tj224__zhenshan_prevent", 1)
      end
    else
      room:setPlayerMark(player, "tj224__zhenshan_used-phase", 1)
      room:changeShield(player, 1)
      if not player.dead then
        room:setPlayerMark(player, "@@tj224__zhenshan_swap", 1)
      end
    end
  end,
})

-- ①：防止下一次伤害
zhenshan:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj224__zhenshan_prevent") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj224__zhenshan_prevent", 0)
    room:sendLog{ type = "#tj224__zhenshan_prevent_log", from = player.id }
    data:preventDamage()
  end,
})

local function doSwap(player)
  local room = player.room
  room:setPlayerMark(player, "@@tj224__zhenshan_swap", 0)
  if player.dead then return end
  local min = math.huge
  for _, p in ipairs(room.alive_players) do
    min = math.min(min, p:getHandcardNum())
  end
  local targets = table.filter(room.alive_players, function(p) return p:getHandcardNum() == min end)
  if table.contains(targets, player) and #targets == 1 then return end
  local to = targets[1]
  if #targets > 1 then
    to = room:askToChoosePlayers(player, {
      targets = targets, min_num = 1, max_num = 1,
      skill_name = zhenshan.name, prompt = "#tj224__zhenshan-swap", cancelable = false,
    })[1] or targets[1]
  end
  if to and to ~= player then
    room:swapAllCards(player, { player, to }, zhenshan.name)
  end
end

-- ②：本阶段结束时交换手牌
zhenshan:addEffect(fk.EventPhaseEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@@tj224__zhenshan_swap") > 0 and target == player.room.current
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    doSwap(player)
  end,
})

zhenshan:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@@tj224__zhenshan_swap") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    doSwap(player)
  end,
})

-- AI：
--   * 选项：护甲 + 换牌在「自己手牌不比手牌最少的其他角色多 1 张以上」时不亏，选护甲；
--     否则选【闪电】（之后防止下一次伤害，正好也挡住【闪电】自己劈中的那次）。
--   * 换牌时并列最少的人里选：自己（不换）→ 友方 → 其他。
zhenshan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local min = math.huge
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      min = math.min(min, p:getHandcardNum())
    end
    local shield, lightning = "tj224__zhenshan_shield", "tj224__zhenshan_lightning"
    if table.contains(choices, shield) and
      (player:getHandcardNum() - min <= 1 or not table.contains(choices, lightning)) then
      return { shield }, 1
    end
    return { table.contains(choices, lightning) and lightning or choices[1] }, 1
  end,
})

zhenshan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if table.contains(targets, ai.player) then return { ai.player }, 1 end
    local to = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    if not to then return {}, 0 end
    return { to }, 1
  end,
})

return zhenshan
