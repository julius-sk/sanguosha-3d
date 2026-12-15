-- General: 谋张昌蒲 (tj054__mouzhangchangpu) / Skill: 严教
-- 选项一的分牌面板借用 tenyear/pkg/tenyear_huicui/skills/yanjiao.lua 的 YanjiaoBox（GPL-3.0）
-- 判断：
--   * 分组和 24 点都是「尽可能」，面板没有给出合法结果（超时、电脑、分错）时，由程序算出最优解代替；
--   * 24 点：该角色声明用哪几张牌，程序验证能否算成 24（失败可重新声明，不选视为算不出）；电脑角色用程序最优解；
--   * 「若有剩余的牌」对两个选项都适用。
local Z = require "packages.tujian.pkg.part09.zcp_util"

local yanjiao = fk.CreateSkill {
  name = "tj054__yanjiao",
}

Fk:loadTranslationTable{
  ["tj054__yanjiao"] = "严教",
  [":tj054__yanjiao"] = "出牌阶段限一次，你可从牌堆顶亮出四张牌然后选择一项和一名角色，1. 该角色尽可能将这些牌分成点数之和相等的两组，你与其各获得其中一组。2.该角色用加、减、乘、除(可加括号)用尽可能多的牌将他们的点数算成24，然后你与其轮流选择一张被用到的牌直到选完。若有剩余的牌，你将其以任意顺序置于牌堆底，然后该角色需弃置等量的牌并失去一点体力。",

  ["#tj054__yanjiao"] = "严教：亮出牌堆顶 %arg 张牌，然后选择一项和一名角色",
  ["tj054__yanjiao_split"] = "分成点数相等的两组",
  ["tj054__yanjiao_24"] = "算 24 点",
  ["#tj054__yanjiao-choose"] = "严教：选择一名角色执行“%arg”",
  ["#tj054__yanjiao-pick"] = "严教：选择一张算出 24 点用到的牌获得",
  ["#tj054__yanjiao-bottom"] = "严教：将剩余的牌以任意顺序置于牌堆底",
  ["#tj054__yanjiao_24_log"] = "%from 用 %arg 张牌算出了 24 点",
  ["#tj054__yanjiao-declare"] = "严教：选择你要用来算出 24 点的牌（尽可能多），不选则视为算不出",
  ["#tj054__yanjiao_24_bad"] = "%from 声明的 %arg 张牌算不出 24 点，请重新声明",
  ["#tj054__yanjiao_24_none"] = "%from 无法算出 24 点",
  ["@tj054__yanjiao"] = "严教+",
}

Fk:addMiniGame{
  name = "tj054__yanjiao",
  qml_path = "packages/tenyear/qml/YanjiaoBox",
  default_choice = function(player, data)
    return {}
  end,
  update_func = function(player, data)
    local room = player.room
    if #data == 1 and data[1] == "confirm" then
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        p:doNotify("UpdateMiniGame", "")
      end
    else
      local dat = json.decode(table.concat(data, ","))
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        p:doNotify("UpdateMiniGame", dat)
      end
    end
  end,
}

local function sum(ids)
  local s = 0
  for _, id in ipairs(ids) do s = s + Fk:getCardById(id).number end
  return s
end

--- 面板回复是否是一个合法的分组（三组正好覆盖亮出的牌，两组点数和相等）
local function validSplit(map, cards)
  if type(map) ~= "table" or #map ~= 3 then return false end
  local all = {}
  for i = 1, 3 do
    if type(map[i]) ~= "table" then return false end
    for _, id in ipairs(map[i]) do
      if not table.contains(cards, id) or table.contains(all, id) then return false end
      table.insert(all, id)
    end
  end
  if #all ~= #cards then return false end
  return #map[2] + #map[3] > 0 and sum(map[2]) == sum(map[3])
end

yanjiao:addEffect("active", {
  anim_type = "support",
  prompt = function(self, player)
    return "#tj054__yanjiao:::" .. (4 + player:getMark("@tj054__yanjiao"))
  end,
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(yanjiao.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = 4 + player:getMark("@tj054__yanjiao")
    room:setPlayerMark(player, "@tj054__yanjiao", 0)
    local cards = room:getNCards(n)
    room:turnOverCardsFromDrawPile(player, cards, yanjiao.name)

    local choice = room:askToChoice(player, {
      choices = { "tj054__yanjiao_split", "tj054__yanjiao_24" },
      skill_name = yanjiao.name,
    })
    local targets = room:getOtherPlayers(player, false)
    if #targets == 0 then
      room:cleanProcessingArea(cards, yanjiao.name)
      return
    end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = yanjiao.name,
      prompt = "#tj054__yanjiao-choose:::" .. choice,
      cancelable = false,
    })[1]

    local rest = {}
    if choice == "tj054__yanjiao_split" then
      local data_table = {}
      for _, p in ipairs(room.players) do
        data_table[p.id] = { cards, player.general, to.general, p == to }
      end
      local req = room:askToMiniGame(room.players, {
        skill_name = yanjiao.name,
        game_type = "tj054__yanjiao",
        data_table = data_table,
      })
      local map = req and req:getResult(to)
      local g1, g2
      if validSplit(map, cards) then
        rest, g1, g2 = map[1], map[2], map[3]
      else
        rest, g1, g2 = Z.bestSplit(cards)
      end
      local moves = {}
      if #g1 > 0 then
        table.insert(moves, { ids = g1, to = player, toArea = Card.PlayerHand, moveReason = fk.ReasonJustMove,
          proposer = to, skillName = yanjiao.name, moveVisible = true })
      end
      if #g2 > 0 then
        table.insert(moves, { ids = g2, to = to, toArea = Card.PlayerHand, moveReason = fk.ReasonJustMove,
          proposer = to, skillName = yanjiao.name, moveVisible = true })
      end
      if #moves > 0 then room:moveCards(table.unpack(moves)) end
    else
      -- 24 点（用户 2026-12-12 裁定）：该角色声明用哪几张牌，程序验证能否算成 24；
      -- 验证失败可以重新声明，一张都不选视为算不出；电脑角色直接用程序算出的最优解
      local used = {}
      if to.id < 0 then
        used = Z.best24(cards)
      else
        -- at most 3 declarations: a timed-out request repeats the same default reply, which used to loop forever;
        -- after 3 wrong declarations fall back to the computed best solution (header rule: 面板没有给出合法结果时用最优解)
        local tries = 0
        while not to.dead do
          tries = tries + 1
          if tries > 3 then
            used = Z.best24(cards)
            break
          end
          local pick = room:askToChooseCards(to, {
            target = to,
            min = 0,
            max = #cards,
            flag = { card_data = { { yanjiao.name, cards } } },
            skill_name = yanjiao.name,
            prompt = "#tj054__yanjiao-declare",
            cancelable = true,
          })
          if #pick == 0 then break end
          local nums = table.map(pick, function(id) return Fk:getCardById(id).number end)
          if Z.can24(nums) then
            used = pick
            break
          end
          room:sendLog{ type = "#tj054__yanjiao_24_bad", from = to.id, arg = #pick, toast = true }
        end
      end
      rest = table.filter(cards, function(id) return not table.contains(used, id) end)
      if #used > 0 then
        room:sendLog{ type = "#tj054__yanjiao_24_log", from = to.id, arg = #used }
      else
        room:sendLog{ type = "#tj054__yanjiao_24_none", from = to.id }
      end
      -- 你与其轮流选择一张被用到的牌（你先选）
      local turn = player
      while #used > 0 do
        local picker = turn
        if picker.dead then picker = (picker == player) and to or player end
        if picker.dead then break end
        local id = #used == 1 and used[1] or room:askToChooseCard(picker, {
          target = picker,
          flag = { card_data = { { yanjiao.name, used } } },
          skill_name = yanjiao.name,
          prompt = "#tj054__yanjiao-pick",
        })
        table.removeOne(used, id)
        room:obtainCard(picker, id, true, fk.ReasonJustMove, picker, yanjiao.name)
        turn = (turn == player) and to or player
      end
    end

    rest = table.filter(rest, function(id) return room:getCardArea(id) == Card.Processing end)
    if #rest > 0 then
      if #rest > 1 and not player.dead then
        local result = room:askToGuanxing(player, {
          cards = rest,
          top_limit = { 0, 0 },
          skill_name = yanjiao.name,
          skip = true,
          area_names = { "", "Bottom" },
          prompt = "#tj054__yanjiao-bottom",
        })
        if result and result.bottom and #result.bottom == #rest then rest = result.bottom end
      end
      room:moveCards{ ids = rest, toArea = Card.DrawPile, moveReason = fk.ReasonPut, skillName = yanjiao.name,
        drawPilePosition = -1, moveVisible = true }
      if not to.dead then
        local n2 = #rest
        if n2 > 0 then
          room:askToDiscard(to, {
            min_num = n2,
            max_num = n2,
            include_equip = true,
            skill_name = yanjiao.name,
            cancelable = false,
          })
        end
        if not to.dead then room:loseHp(to, 1, yanjiao.name) end
      end
    end
    room:cleanProcessingArea(cards, yanjiao.name)
  end,
})

yanjiao:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@tj054__yanjiao", 0)
end)

-- AI：总是发动（自己至少拿到牌）。选项和角色一起定：用程序的最优分组/最优 24 点（电脑目标正是这么分）
-- 估算「我得几张、对方得几张、剩几张」；对敌人：剩牌让其弃牌并失去体力，加分；对队友：剩牌扣分。
-- 选了 24 点且目标是真人时按电脑的估算处理（真人可能算得更少）。
local plans = {}
local function plan(ai)
  local player = ai.player
  local cards = table.simpleClone(ai.room.processing_area)
  local outcome = {}
  local rest, g1, g2 = Z.bestSplit(cards)
  outcome.tj054__yanjiao_split = { mine = #g1, theirs = #g2, rest = #rest }
  local used = Z.best24(cards)
  outcome.tj054__yanjiao_24 = { mine = (#used + 1) // 2, theirs = #used // 2, rest = #cards - #used }
  local best, best_v = { "tj054__yanjiao_split", nil }, -9999
  for choice, o in pairs(outcome) do
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      local punish = o.rest > 0 and (math.min(o.rest, #p:getCardIds("he")) * 50 + (p.hp <= 1 and 400 or 200)) or 0
      local v = o.mine * 50
      if ai:isEnemy(p) then v = v + punish - o.theirs * 50 else v = v - punish + o.theirs * 50 end
      if v > best_v then best, best_v = { choice, p }, v end
    end
  end
  plans[player.id] = best
  return best
end

yanjiao:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    return { {}, {} }, 100
  end,
})
yanjiao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return { plan(ai)[1] }, 1
  end,
})
yanjiao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local want = (plans[ai.player.id] or {})[2]
    local targets = ai:getEnabledTargets()
    if want and table.contains(targets, want) then return { want }, 1 end
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return { targets[1] }, 1
  end,
})

return yanjiao
