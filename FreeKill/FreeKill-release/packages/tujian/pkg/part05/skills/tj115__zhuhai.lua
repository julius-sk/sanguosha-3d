-- General: tj115__mouxushu (谋徐庶)  Skill: 诛害
-- adapted from standard_ex/pkg/general/skills/zhuhai.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：将一张手牌当任意一种伤害牌或【过河拆桥】对其使用（官方是使用【杀】）；
-- 所用手牌为♠字母牌（A/J/Q/K）时可以继续发动。牌面没写无距离限制，所以距离照常。

local zhuhai = fk.CreateSkill{
  name = "tj115__zhuhai",
}

Fk:loadTranslationTable{
  ["tj115__zhuhai"] = "诛害",
  [":tj115__zhuhai"] = "其他角色的结束阶段，若其本回合造成过伤害，你可以将一张手牌当任意一张伤害牌或【过河拆桥】对其使用。若此牌为♠字母牌，你可以继续对其发动此技能。",

  ["#tj115__zhuhai-ask"] = "诛害：你可以将一张手牌当任意伤害牌或【过河拆桥】对 %dest 使用",
}

--- 可选的牌名：只指定一个目标的伤害牌（群体伤害牌无法「对其使用」），加上过河拆桥
local function names()
  local ret = {}
  for _, name in ipairs(Fk:getAllCardNames("bt")) do
    local c = Fk.all_card_types[name]
    if c and c.is_damage_card and not c.multiple_targets then
      table.insert(ret, name)
    end
  end
  table.insertIfNeed(ret, "dismantlement")
  return ret
end

---@param player ServerPlayer
---@param target ServerPlayer
---@param skip boolean
local function ask(player, target, skip)
  return player.room:askToUseVirtualCard(player, {
    name = names(),
    skill_name = zhuhai.name,
    prompt = "#tj115__zhuhai-ask::" .. target.id,
    cancelable = true,
    card_filter = { n = 1, pattern = ".|.|.|hand" },
    extra_data = {
      bypass_times = true,
      extraUse = true,
      exclusive_targets = { target.id },
    },
    skip = skip,
  })
end

local function isSpadeLetter(use)
  local ids = Card:getIdList(use.card)
  if #ids ~= 1 then return false end
  local c = Fk:getCardById(ids[1])
  return c.suit == Card.Spade and table.contains({ 1, 11, 12, 13 }, c.number)
end

zhuhai:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhuhai.name) and player ~= target and target.phase == Player.Finish and not target.dead and
      not player:isKongcheng() and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == target
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local use = ask(player, target, true)
    if use then
      event:setCostData(self, { extra_data = use, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).extra_data
    while use do
      local again = isSpadeLetter(use)
      room:useCard(use)
      if not again or player.dead or target.dead or player:isKongcheng() then break end
      use = ask(player, target, true)
    end
  end,
})

-- AI：只对敌人用；用最不值钱的手牌（同价位优先♠字母牌，可继续发动），牌名挑模拟收益最高的
zhuhai:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then return nil end
    local ex = ai.data[4] or {}
    local to = ex.exclusive_targets and ai.room:getPlayerById(ex.exclusive_targets[1])
    if not (to and ai:isEnemy(to)) then return nil end
    local hand = ai.player:getCardIds("h")
    if #hand == 0 then return nil end
    ai:sortCards(hand, "keep_value")
    local id = hand[1]
    for i = 1, math.min(3, #hand) do
      local c = Fk:getCardById(hand[i])
      if c.suit == Card.Spade and table.contains({ 1, 11, 12, 13 }, c.number) then id = hand[i] break end
    end
    local best, best_val = nil, 0
    for _, name in ipairs(ex.choices or {}) do
      local card = Fk:cloneCard(name)
      card:addSubcard(id)
      card.skillName = self.skill_name
      if ai.player:canUseTo(card, to, ex) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { to }, card = card }
        end)
        if v > best_val then best, best_val = name, v end
      end
    end
    if not best then return nil end
    return { { id }, { to }, best }, best_val
  end,
})

return zhuhai
