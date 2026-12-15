-- General: 马良 (tj144__maliang) / Skill: 协穆
-- original (kingdom choice idea from sp/pkg/sp/skills/xiemu.lua)
local xiemu = fk.CreateSkill {
  name = "tj144__xiemu",
}

Fk:loadTranslationTable{
  ["tj144__xiemu"] = "协穆",
  [":tj144__xiemu"] = "准备阶段或结束阶段，你可以弃置X张【杀】并秘密选择一个势力，然后直到你下回合开始限X次，该势力的角色使用牌指定其他势力角色为目标后，你可以令此其他势力角色视为发动一次【洞烛先机】。",

  ["#tj144__xiemu-discard"] = "协穆：你可以弃置任意张【杀】并秘密选择一个势力",
  ["#tj144__xiemu-kingdom"] = "协穆：秘密选择一个势力",
  ["#tj144__xiemu-invoke"] = "协穆：是否令 %dest 视为发动一次【洞烛先机】（观看牌堆顶两张牌并调整顺序，然后摸两张牌）？",
  ["@tj144__xiemu"] = "协穆",
}

xiemu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiemu.name) and
      (player.phase == Player.Start or player.phase == Player.Finish) and
      table.find(player:getCardIds("he"), function(id)
        return Fk:getCardById(id).trueName == "slash" and not player:prohibitDiscard(id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      pattern = "slash",
      skill_name = xiemu.name,
      prompt = "#tj144__xiemu-discard",
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:throwCard(cards, xiemu.name, player, player)
    if player.dead then return end
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    -- the choice is made privately; only the remaining count is shown
    local kingdom = room:askToChoice(player, {
      choices = kingdoms,
      skill_name = xiemu.name,
      prompt = "#tj144__xiemu-kingdom",
    })
    room:setPlayerMark(player, "tj144__xiemu_kingdom", kingdom)
    room:setPlayerMark(player, "@tj144__xiemu", #cards)
  end,
})

-- "视为发动一次【洞烛先机】": look at the top two cards, arrange them on top/bottom, then draw two
xiemu:addEffect(fk.TargetSpecified, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local kingdom = player:getMark("tj144__xiemu_kingdom")
    return kingdom ~= 0 and player:getMark("@tj144__xiemu") > 0 and not player.dead and
      target and target.kingdom == kingdom and
      not data.to.dead and data.to.kingdom ~= kingdom
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xiemu.name,
      prompt = "#tj144__xiemu-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    room:removePlayerMark(player, "@tj144__xiemu", 1)
    if player:getMark("@tj144__xiemu") == 0 then
      room:setPlayerMark(player, "tj144__xiemu_kingdom", 0)
    end
    room:askToGuanxing(to, {
      cards = room:getNCards(2),
      skill_name = xiemu.name,
    })
    if not to.dead then
      to:drawCards(2, xiemu.name)
    end
  end,
})

-- AI. Kingdom score: helped = friends of another kingdom targeted by that kingdom's users (enemies ideally).
local function kingdomScore(ai, k)
  local s = 0
  for _, p in ipairs(ai.room.alive_players) do
    if p.kingdom == k then
      for _, q in ipairs(ai.room.alive_players) do
        if q.kingdom ~= k then
          if ai:isEnemy(p) and ai:isFriend(q) then s = s + 1
          elseif ai:isFriend(p) and ai:isEnemy(q) then s = s - 1 end
        end
      end
    end
  end
  return s
end

local function bestKingdom(ai)
  local best, score = nil, 0
  for _, p in ipairs(ai.room.alive_players) do
    local s = kingdomScore(ai, p.kingdom)
    if s > score then best, score = p.kingdom, s end
  end
  return best
end

-- discard: only in the finish phase (slashes are spent), all but one slash (or the only one)
xiemu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    if ai.player.phase ~= Player.Finish or not bestKingdom(ai) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local n = #cards >= 2 and #cards - 1 or #cards
    return table.slice(cards, 1, n + 1), 1
  end,
})

xiemu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local best, score = choices[1], -999
    for _, k in ipairs(choices) do
      local s = kingdomScore(ai, k)
      if s > score then best, score = k, s end
    end
    return { best }, 1
  end,
})

-- grant 洞烛先机 only to friends
xiemu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

xiemu:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj144__xiemu_kingdom") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj144__xiemu_kingdom", 0)
    room:setPlayerMark(player, "@tj144__xiemu", 0)
  end,
})

return xiemu
