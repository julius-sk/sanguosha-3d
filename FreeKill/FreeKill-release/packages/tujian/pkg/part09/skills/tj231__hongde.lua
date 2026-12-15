-- General: 谋步骘 (tj231__moubuzhi) / Skill: 弘德
-- adapted from offline_new/pkg/zhencang/skills/hongde.lua (first clause is original)
local hongde = fk.CreateSkill {
  name = "tj231__hongde",
}

Fk:loadTranslationTable{
  ["tj231__hongde"] = "弘德",
  [":tj231__hongde"] = "①回合开始时或结束时，你可以令一名手牌区/装备区里牌数为全场最多的角色将此区域内的牌数弃置至不为全场唯一最多，然后令一名角色摸弃牌数张牌/回复弃牌数点体力。②当你一次性得到或失去至少两张牌后，你可以令一名本回合未以此法选择过的其他角色摸等量的牌。",

  ["#tj231__hongde-area"] = "弘德：你可以选择一个区域，令该区域牌数全场最多的一名角色弃牌至不为唯一最多",
  ["tj231__hongde_hand"] = "手牌区（然后令一名角色摸牌）",
  ["tj231__hongde_equip"] = "装备区（然后令一名角色回复体力）",
  ["#tj231__hongde-max"] = "弘德：选择一名%arg牌数全场最多的角色",
  ["#tj231__hongde-discard"] = "弘德：请弃置%arg中的%arg2张牌",
  ["#tj231__hongde-draw"] = "弘德：令一名角色摸%arg张牌",
  ["#tj231__hongde-recover"] = "弘德：令一名角色回复%arg点体力",
  ["#tj231__hongde-choose"] = "弘德：你可以令一名其他角色摸%arg张牌",
}

local function areaCount(p, area)
  return #p:getCardIds(area)
end

local function maxPlayers(room, area)
  local max = 0
  for _, p in ipairs(room.alive_players) do
    max = math.max(max, areaCount(p, area))
  end
  if max == 0 then return {} end
  return table.filter(room.alive_players, function(p)
    return areaCount(p, area) == max
  end)
end

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongde.name) and
      (#maxPlayers(player.room, "h") > 0 or #maxPlayers(player.room, "e") > 0)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "tj231__hongde_hand", "tj231__hongde_equip", "Cancel" }
    local choices = {}
    if #maxPlayers(room, "h") > 0 then table.insert(choices, all_choices[1]) end
    if #maxPlayers(room, "e") > 0 then table.insert(choices, all_choices[2]) end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = hongde.name,
      prompt = "#tj231__hongde-area",
    })
    if choice ~= all_choices[1] and choice ~= all_choices[2] then return false end
    local area = choice == all_choices[1] and "h" or "e"
    local tos = room:askToChoosePlayers(player, {
      targets = maxPlayers(room, area),
      min_num = 1,
      max_num = 1,
      prompt = "#tj231__hongde-max:::"..(area == "h" and "$Hand" or "$Equip"),
      skill_name = hongde.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, {tos = tos, choice = area})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    local to, area = cost.tos[1], cost.choice
    -- discard down to the second highest count; nothing to discard when tied for the most
    local second = 0
    for _, p in ipairs(room.alive_players) do
      if p ~= to then
        second = math.max(second, areaCount(p, area))
      end
    end
    local n = areaCount(to, area) - second
    if n <= 0 then return end
    local ids = table.filter(to:getCardIds(area), function(id)
      return not to:prohibitDiscard(id)
    end)
    n = math.min(n, #ids)
    if n == 0 then return end
    local cards = room:askToDiscard(to, {
      min_num = n,
      max_num = n,
      include_equip = area == "e",
      pattern = tostring(Exppattern{ id = ids }),
      skill_name = hongde.name,
      prompt = "#tj231__hongde-discard:::"..(area == "h" and "$Hand" or "$Equip")..":"..n,
      cancelable = false,
    })
    local x = #cards
    if x == 0 or player.dead then return end
    if area == "h" then
      local tos = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj231__hongde-draw:::"..x,
        skill_name = hongde.name,
        cancelable = false,
      })
      local p = tos[1] or player
      p:drawCards(x, hongde.name)
    else
      local targets = table.filter(room.alive_players, function(p)
        return p:isWounded()
      end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj231__hongde-recover:::"..x,
        skill_name = hongde.name,
        cancelable = false,
      })
      local p = tos[1] or targets[1]
      room:recover{
        who = p,
        num = math.min(x, p.maxHp - p.hp),
        recoverBy = player,
        skillName = hongde.name,
      }
    end
  end,
}

hongde:addEffect(fk.TurnStart, spec)
hongde:addEffect(fk.TurnEnd, spec)

hongde:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(hongde.name) then
      local gain, lose = 0, 0
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          gain = gain + #move.moveInfo
        end
        if move.from == player and not (move.to == player and
          (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip)) then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              lose = lose + 1
            end
          end
        end
      end
      local n = math.max(gain, lose)
      if n > 1 and
        table.find(player.room:getOtherPlayers(player, false), function (p)
          return not table.contains(player:getTableMark("tj231__hongde-turn"), p.id)
        end) then
        event:setCostData(self, {choice = n})
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not table.contains(player:getTableMark("tj231__hongde-turn"), p.id)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = hongde.name,
      prompt = "#tj231__hongde-choose:::"..n,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to, choice = n})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = event:getCostData(self).choice
    room:addTableMark(player, "tj231__hongde-turn", to.id)
    to:drawCards(n, hongde.name)
  end,
})

-- AI：①只拿「唯一最多」的敌人开刀：手牌区（然后给队友摸牌）或装备区（要有受伤的队友可回血），
-- 按弃牌数估值取较优；②摸牌只给队友
local function excess(room, p, area)
  local second = 0
  for _, q in ipairs(room.alive_players) do
    if q ~= p then second = math.max(second, areaCount(q, area)) end
  end
  return areaCount(p, area) - second
end
local function bestVictim(ai, area)
  local best, n = nil, 0
  for _, p in ipairs(maxPlayers(ai.room, area)) do
    local x = excess(ai.room, p, area)
    if ai:isEnemy(p) and x > n then best, n = p, x end
  end
  return best, n
end
hongde:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local _, nh = bestVictim(ai, "h")
    local _, ne = bestVictim(ai, "e")
    local wounded = table.find(ai.room.alive_players, function(p) return ai:isFriend(p) and p:isWounded() end)
    local vh = table.contains(choices, "tj231__hongde_hand") and nh * 2 or 0
    local ve = (table.contains(choices, "tj231__hongde_equip") and wounded) and ne * 3 or 0
    if ve > 0 and ve >= vh then return { "tj231__hongde_equip" }, 1 end
    if vh > 0 then return { "tj231__hongde_hand" }, 1 end
    return { "Cancel" }, 0
  end,
})
hongde:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    local friends = table.filter(targets, function(p) return ai:isFriend(p) end)
    if prompt:startsWith("#tj231__hongde-max") then
      local area = prompt:find("Equip") and "e" or "h"
      local best = bestVictim(ai, area)
      return best and { best } or {}, 1
    elseif prompt:startsWith("#tj231__hongde-recover") then
      table.sort(friends, function(a, b) return a.hp < b.hp end)
      return { friends[1] or targets[1] }, 1
    end
    -- 摸牌（-draw 不可取消，-choose 可取消）：手牌最少的队友
    table.sort(friends, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    if friends[1] then return { friends[1] }, 1 end
    if prompt:startsWith("#tj231__hongde-draw") then return { targets[1] }, 1 end
    return {}, 0
  end,
})

return hongde
