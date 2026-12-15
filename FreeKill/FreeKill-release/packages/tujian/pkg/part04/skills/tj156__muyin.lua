-- General: 族吴苋 (tj156__zuwuxian)
-- Skill: 穆荫 (tj156__muyin)
-- adapted from ol/pkg/menfa/skills/muyin.lua

local muyin = fk.CreateSkill{
  name = "tj156__muyin",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["tj156__muyin"] = "穆荫",
  [":tj156__muyin"] = "宗族技，回合开始时，你可以令一名手牌上限不为全场最大的同族角色获得一个阴阳鱼，其回合结束时从牌堆中获得一张红桃基本牌。",

  ["#tj156__muyin-choose"] = "穆荫：你可以令一名同族角色获得一个阴阳鱼，其回合结束时获得一张<font color='red'>♥</font>基本牌",
  ["@@tj156__muyin"] = "穆荫",
}

-- 陈留吴氏: generals whose internal name ends with one of these (prefixes such as "zu", "tjNNN__" are ignored)
local family = { "wuxian", "wuban", "wukuang", "wuyi", "wuqiao" }

---@param player Player
---@param target Player
local function isFamily(player, target)
  if player == target then return true end
  for _, g in ipairs({ target.general, target.deputyGeneral }) do
    if g and g ~= "" then
      local name = g:split("__")
      name = name[#name]
      for _, m in ipairs(family) do
        if name:endsWith(m) then return true end
      end
    end
  end
  return false
end

---@param player ServerPlayer
local function getTargets(player)
  local room = player.room
  return table.filter(room.alive_players, function(p)
    return isFamily(player, p) and
      not table.every(room.alive_players, function(q)
        return p:getMaxCards() >= q:getMaxCards()
      end)
  end)
end

muyin:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(muyin.name) and #getTargets(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = getTargets(player),
      skill_name = muyin.name,
      prompt = "#tj156__muyin-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, "@tj02__yinyangfish", 1)
    if not to:hasSkill("tj02__yinyangfish&", true) then
      room:handleAddLoseSkills(to, "tj02__yinyangfish&", nil, false, true)
    end
    room:addPlayerMark(to, "@@tj156__muyin", 1)
  end,
})

muyin:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj156__muyin") > 0 and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@@tj156__muyin")
    room:setPlayerMark(player, "@@tj156__muyin", 0)
    local cards = room:getCardsFromPileByRule(".|.|heart|.|.|basic", n)
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, muyin.name, nil, true, player)
    end
  end,
})

-- AI：只给队友（通常就是自己），手牌最少的优先
muyin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return muyin
