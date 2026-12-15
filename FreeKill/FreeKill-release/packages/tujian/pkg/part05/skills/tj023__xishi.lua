-- General: 谋荀攸 (tj023__mouxunyou) / Skill: 析势
-- 原创实现。判断：
--   * 「秘密选择」：你选的牌只有你知道，对方在不知道的情况下选择弃置至多两张手牌（可以不弃）；
--   * 没被弃置：你获得此牌，然后可以重铸任意张牌（可以 0 张），并且本轮你受到伤害后也可以发动析势（每次受伤一次）；
--   * 被弃置：对方摸一张牌，并且本轮受伤后不能再发动——每次发动都重新判断条件（用户 2026-12-12 裁定）。
local xishi = fk.CreateSkill {
  name = "tj023__xishi",
}

Fk:loadTranslationTable{
  ["tj023__xishi"] = "析势",
  [":tj023__xishi"] = "每轮开始时，你选择一名其他角色，观看其手牌并秘密选择其中一张牌，然后其可选择弃置至多2张手牌，若未弃置你选择的牌，你获得此牌并重铸任意张牌且本轮你受到伤害后也可发动“析势”；若弃置了你选择的牌，其摸一张牌。",

  ["#tj023__xishi-choose"] = "析势：选择一名其他角色，观看其手牌并秘密选择其中一张",
  ["#tj023__xishi-discard"] = "析势：%src 秘密选了你的一张手牌，你可以弃置至多两张手牌（弃中则你摸一张牌，否则其获得该牌）",
  ["#tj023__xishi-recast"] = "析势：你可以重铸任意张牌",
  ["@@tj023__xishi-round"] = "析势",
}

local function doXishi(player)
  local room = player.room
  local targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
  if #targets == 0 then return end
  local to = room:askToChoosePlayers(player, {
    targets = targets,
    min_num = 1,
    max_num = 1,
    skill_name = xishi.name,
    prompt = "#tj023__xishi-choose",
    cancelable = false,
  })[1]
  if not to then return end
  local id = room:askToChooseCard(player, {
    target = to,
    flag = { card_data = { { to.general, to:getCardIds("h") } } },
    skill_name = xishi.name,
  })
  local discarded = room:askToDiscard(to, {
    min_num = 0,
    max_num = 2,
    include_equip = false,
    skill_name = xishi.name,
    cancelable = true,
    prompt = "#tj023__xishi-discard:" .. player.id,
  })
  if table.contains(discarded, id) then
    -- 每次发动都重新判断：这次被弃中，本轮受伤后不能再发动（用户 2026-12-12 裁定）
    room:setPlayerMark(player, "@@tj023__xishi-round", 0)
    if not to.dead then to:drawCards(1, xishi.name) end
    return
  end
  if player.dead then return end
  if table.contains(to:getCardIds("h"), id) then
    room:obtainCard(player, id, false, fk.ReasonPrey, player, xishi.name)
  end
  if player.dead then return end
  room:setPlayerMark(player, "@@tj023__xishi-round", 1)
  if not player:isNude() then
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = xishi.name,
      prompt = "#tj023__xishi-recast",
      cancelable = true,
    })
    if #cards > 0 then room:recastCard(cards, player, xishi.name) end
  end
end

xishi:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xishi.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    doXishi(player)
  end,
})

xishi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xishi.name) and player:getMark("@@tj023__xishi-round") > 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
  end,
  on_use = function(self, event, target, player, data)
    doXishi(player)
  end,
})

-- AI：选手牌最多的敌人（没有就手牌最多的人）；受伤后总发动。
--     被选的角色：是荀攸的敌人且手牌≤2 时弃光手牌（必中，摸一张），否则不弃。重铸：不重铸（取消）。
--     秘密选牌是 askToChooseCard（单张），没有可挂的策略，引擎随机。
xishi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

xishi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_val
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = p:getHandcardNum() + (ai:isEnemy(p) and 100 or 0)
      if not best or v > best_val then best, best_val = p, v end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

xishi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local src = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2]))
    local hand = ai:getEnabledCards()
    if src and ai:isEnemy(src) and #hand > 0 and #hand <= 2 and ai.player:getHandcardNum() <= 2 then
      return hand, 1
    end
    return {}, 0
  end,
})

return xishi
