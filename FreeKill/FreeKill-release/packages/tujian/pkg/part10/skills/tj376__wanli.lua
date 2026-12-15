-- General: 鲁肃 (tj376__lusu) / Skill: 万利 (tj376__wanli)
-- adapted from sxrm/pkg/rage/skills/wanli.lua (GPL-3.0)；「每轮开始时」「死亡时获得其所有牌」「拼点提前还牌」三处是图鉴牌面新增的。
--
-- 用户裁定（2026-12-11）：每轮可以再借给一名新的角色，每名「万利」角色的周期各自从借出的那一轮算起
--   （借出的那一轮算第一轮，第四轮结束时还牌）。
-- 取舍（牌面没写清的地方）：
--   * 每轮只能借给当前没有欠牌的角色（已还清的角色可以再借，周期重新算）。
--   * 「提前一轮」= 该角色还牌的轮次减 1（已到期就在本轮结束时还）。
--   * 摸牌阶段多摸三张不叠加：只要有一名「万利」角色已还牌或死亡就多摸三张。
--   * 拼点：先摸一张牌，然后选一名还欠牌的「万利」角色拼点。
local wanli = fk.CreateSkill{
  name = "tj376__wanli",
}

Fk:loadTranslationTable{
  ["tj376__wanli"] = "万利",
  [":tj376__wanli"] = "每轮开始时，你可以交给一名其他角色任意张牌，第四轮结束时若你存活，其交给你三倍数量的牌（不足则全给并失去所有技能）；若其已还牌或死亡，你摸牌阶段多摸三张牌；其死亡时你获得其所有牌。当你成为黑色牌的目标后，你可以摸一张牌与“万利”角色拼点：若你赢，其提前一轮还牌。",

  ["#tj376__wanli-invoke"] = "万利：交给一名其他角色任意张牌，第四轮结束时其需交给你三倍的牌！",
    ["#tj376__wanli-give"] = "万利：请交给 %src %arg张牌",
  ["#tj376__wanli-pindian"] = "万利：你可以摸一张牌并与一名“万利”角色拼点，若你赢，其提前一轮还牌",
  ["@tj376__wanli_debt"] = "万利欠",
  ["#tj376__wanli_advance"] = "%from 的“万利”还牌时间提前至第 %arg 轮结束时",
  ["#tj376__wanli-invoke2"] = "万利：交给一名没有欠牌的其他角色任意张牌，三轮后的轮次结束时其需交给你三倍的牌！",
}

local MARK = "tj376__wanli"       -- 未还清的借出：{ { 角色 id, 借出数, 还牌的轮次 }, ... }
local DONE = "tj376__wanli_done"  -- 有「万利」角色已还牌或死亡（摸牌阶段多摸三张）

---@param player Player
---@return table[]
local function loans(player)
  local mark = player:getMark(MARK)
  return type(mark) == "table" and mark or {}
end

---@param player ServerPlayer
---@param list table[]
local function setLoans(player, list)
  player.room:setPlayerMark(player, MARK, #list > 0 and list or 0)
end

--- 还欠牌且存活的「万利」角色
---@param player ServerPlayer
---@return ServerPlayer[]
local function debtors(player)
  local room = player.room
  local ret = {}
  for _, l in ipairs(loans(player)) do
    local p = room:getPlayerById(l[1])
    if p and not p.dead then table.insert(ret, p) end
  end
  return ret
end

wanli:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(wanli.name) and not player:isNude()) then return false end
    local owing = debtors(player)
    return table.find(player.room:getOtherPlayers(player, false), function(p)
      return not table.contains(owing, p)
    end) ~= nil
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local owing = debtors(player)
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 999,
      min_num = 1,
      max_num = 1,
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return not table.contains(owing, p) end),
      skill_name = wanli.name,
      prompt = "#tj376__wanli-invoke2",
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    local list = table.simpleClone(loans(player))
    -- 借出的这一轮算第一轮，第四轮结束时还
    table.insert(list, { to.id, #cards, room:getBanner("RoundCount") + 3 })
    setLoans(player, list)
    room:setPlayerMark(to, "@tj376__wanli_debt", 3 * #cards)
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, wanli.name, nil, false, player)
  end,
})

wanli:addEffect(fk.RoundEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if not player:hasSkill(wanli.name) then return false end
    local round = player.room:getBanner("RoundCount")
    return table.find(loans(player), function(l)
      local p = player.room:getPlayerById(l[1])
      return p and not p.dead and round >= l[3]
    end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local round = room:getBanner("RoundCount")
    for _, l in ipairs(table.simpleClone(loans(player))) do
      local to = room:getPlayerById(l[1])
      if player.dead then break end
      if to and not to.dead and round >= l[3] then
        setLoans(player, table.filter(loans(player), function(x) return x[1] ~= l[1] end))
        room:setPlayerMark(player, DONE, 1)
        room:setPlayerMark(to, "@tj376__wanli_debt", 0)
        room:doIndicate(player, { to })
        local n = 3 * l[2]
        local all = to:getCardIds("he")
        local cards
        if #all <= n then
          cards = table.simpleClone(all)
        else
          cards = room:askToCards(to, {
            min_num = n,
            max_num = n,
            include_equip = true,
            prompt = "#tj376__wanli-give:"..player.id.."::"..n,
            skill_name = wanli.name,
            cancelable = false,
          })
        end
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, wanli.name, nil, false, to)
        end
        if #cards < n and not to.dead then
          local skills = to:getSkillNameList()
          if #skills > 0 then
            room:handleAddLoseSkills(to, "-"..table.concat(skills, "|-"))
          end
        end
      end
    end
  end,
})

wanli:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanli.name) and player:getMark(DONE) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.n = data.n + 3
  end,
})

-- 其死亡时你获得其所有牌
wanli:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wanli.name) and
      table.find(loans(player), function(l) return l[1] == target.id end) ~= nil
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    setLoans(player, table.filter(loans(player), function(x) return x[1] ~= target.id end))
    room:setPlayerMark(player, DONE, 1)
    room:setPlayerMark(target, "@tj376__wanli_debt", 0)
    if not target:isNude() then
      room:moveCardTo(target:getCardIds("he"), Card.PlayerHand, player, fk.ReasonPrey, wanli.name, nil, false, player)
    end
  end,
})

-- 成为黑色牌的目标后：摸一张牌并与一名「万利」角色拼点，赢则其提前一轮还牌
wanli:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanli.name) and data.card.color == Card.Black and
      #debtors(player) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local to = player.room:askToChoosePlayers(player, {
      targets = debtors(player),
      min_num = 1,
      max_num = 1,
      skill_name = wanli.name,
      prompt = "#tj376__wanli-pindian",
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
    player:drawCards(1, wanli.name)
    if player.dead or to.dead or not player:canPindian(to) then return end
    local pindian = player:pindian({ to }, wanli.name)
    if pindian.results[to].winner == player then
      local list = table.simpleClone(loans(player))
      for i, l in ipairs(list) do
        if l[1] == to.id then
          list[i] = { l[1], l[2], math.max(l[3] - 1, 1) }
          setLoans(player, list)
          room:sendLog{ type = "#tj376__wanli_advance", from = to.id, arg = list[i][3] }
          break
        end
      end
    end
  end,
})

-- AI 借牌：每轮开始借 1 张最不值钱的牌（不借【桃】）给牌最少的敌人——到期要还 3 张，还不起就失去所有技能；
-- 第 3 轮以后借出的牌多半等不到还牌，不再借。
local function lendPlan(ai)
  if ai.mem.wanli ~= nil then return ai.mem.wanli end
  local plan = false
  if (ai.room:getBanner("RoundCount") or 1) <= 3 then
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") < #best:getCardIds("he")) then best = p end
    end
    if best and #cards > 0 then plan = { best, { cards[1] } } end
  end
  ai.mem.wanli = plan
  return plan
end
wanli:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = lendPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = lendPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
-- 还牌（欠债者）：交出最不值钱的牌。
wanli:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.num or 1) + 1), 0
  end,
})
-- 成为黑色牌目标后摸一张并与欠债者拼点：手里有点数 ≥ 11 的牌才发动。
wanli:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if not table.find(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).number >= 11 end) then
      return {}, 0
    end
    local t = ai:getEnabledTargets()
    if #t > 0 then return { t[1] }, 1 end
    return {}, 0
  end,
})

return wanli
