-- General: tj253__zhangyao (张媱)  Skill: 怨语
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuanyu.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：每轮开始时发动（不是出牌阶段）；摸两张；“怨”扣置（背面朝上）；秘密选择角色（不显示标记）。

local yuanyu = fk.CreateSkill {
  name = "tj253__yuanyu",
  derived_piles = "tj253__yuan",
}

Fk:loadTranslationTable{
  ["tj253__yuanyu"] = "怨语",
  [":tj253__yuanyu"] = "每轮开始时，你可以摸两张牌并将一张手牌扣置于武将牌上，称为“怨”。然后你秘密选择一名其他角色，你与其的弃牌阶段开始时，或其造成1点伤害后，其将一张手牌扣置入“怨”直到你发动“夕颜”。",

  ["tj253__yuan"] = "怨",
  ["#tj253__yuanyu-invoke"] = "怨语：是否摸两张牌，然后将一张手牌扣置为“怨”并秘密选择一名其他角色？",
  ["#tj253__yuanyu-choose"] = "怨语：选择一张手牌扣置为“怨”，并秘密选择一名其他角色",
  ["#tj253__yuanyu-put"] = "怨语：请将一张手牌扣置为 %src 的“怨”",
}

-- 第一个效果的 on_use 也被「夕颜」借用（「然后你可以发动一次怨语」），所以不依赖 event / data。
yuanyu:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuanyu.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yuanyu.name,
      prompt = "#tj253__yuanyu-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, yuanyu.name)
    if player.dead or player:isKongcheng() or #room:getOtherPlayers(player, false) == 0 then return end
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      prompt = "#tj253__yuanyu-choose",
      skill_name = yuanyu.name,
      cancelable = false,
      no_indicate = true,
    })
    if #to > 0 and card and #card > 0 then
      -- 秘密选择：只记在自己身上，不给对方挂可见标记
      room:addTableMarkIfNeed(player, "tj253__yuanyu_targets", to[1].id)
      player:addToPile("tj253__yuan", card, false, yuanyu.name)
    end
  end,
})

---@param player ServerPlayer
---@param to ServerPlayer
local function putYuan(player, to)
  if to.dead or to:isKongcheng() or player.dead then return end
  local card = player.room:askToCards(to, {
    min_num = 1,
    max_num = 1,
    include_equip = false,
    prompt = "#tj253__yuanyu-put:" .. player.id,
    skill_name = yuanyu.name,
    cancelable = false,
  })
  if #card > 0 then
    player:addToPile("tj253__yuan", card, false, yuanyu.name)
  end
end

yuanyu:addEffect(fk.Damage, {
  anim_type = "control",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuanyu.name) and target and not target:isKongcheng() and
      table.contains(player:getTableMark("tj253__yuanyu_targets"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    putYuan(player, target)
  end,
})

yuanyu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yuanyu.name) and target.phase == Player.Discard then
      if target == player then
        return table.find(player:getTableMark("tj253__yuanyu_targets"), function(id)
          local p = player.room:getPlayerById(id)
          return not p:isKongcheng() and not p.dead
        end) ~= nil
      else
        return not target:isKongcheng() and table.contains(player:getTableMark("tj253__yuanyu_targets"), target.id)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = { target }
    if target == player then
      tos = table.filter(room.alive_players, function(p)
        return table.contains(player:getTableMark("tj253__yuanyu_targets"), p.id)
      end)
    end
    room:sortByAction(tos)
    event:setCostData(self, { tos = tos })
    return true
  end,
  on_use = function(self, event, target, player, data)
    for _, to in ipairs(event:getCostData(self).tos) do
      if player.dead then break end
      if table.contains(player:getTableMark("tj253__yuanyu_targets"), to.id) then
        putYuan(player, to)
      end
    end
  end,
})

yuanyu:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "tj253__yuanyu_targets", 0)
end)

-- AI：总是发动；扣置最不值钱的手牌，秘密选手牌最多的敌人；被要求扣置“怨”时交最不值钱的手牌
local function yuanyuPlan(ai)
  if ai.mem.tj253_yuanyu ~= nil then return ai.mem.tj253_yuanyu end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local best, n = nil, -1
  for _, p in ipairs(ai:getEnabledTargets()) do
    local v = p:getHandcardNum() + (ai:isEnemy(p) and 100 or 0) - (ai:isFriend(p) and 100 or 0)
    if v > n then best, n = p, v end
  end
  local plan = (best and cards[1]) and { best, cards[1] } or false
  ai.mem.tj253_yuanyu = plan
  return plan
end
yuanyu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
yuanyu:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = yuanyuPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = yuanyuPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
yuanyu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 0
  end,
})

return yuanyu
