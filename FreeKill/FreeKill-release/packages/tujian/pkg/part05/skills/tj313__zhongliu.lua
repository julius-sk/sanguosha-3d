-- General: tj313__zuwangyun (族王允)  Skill: 中流
-- 原创（与 OL 族王允〖中流〗同名，效果完全不同）。
-- 同族：自己，或武将内部名以 wangyun/wangling/wanghun/wanglun/wangguang/wangmingshan/wangchang/wangshen 结尾的角色。

local zhongliu = fk.CreateSkill {
  name = "tj313__zhongliu",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["tj313__zhongliu"] = "中流",
  [":tj313__zhongliu"] = "宗族技，每个回合结束，若同族角色本回合在摸牌阶段外获得过手牌，其可选择一项：1.令一名角色将手牌调整至其体力值；"..
  "2.令一名角色将体力值调整至其手牌数。（每轮每项限一次）",

  ["#tj313__zhongliu-choice"] = "中流（%src）：你可以选择一项",
  ["tj313__zhongliu_hand"] = "令一名角色将手牌调整至其体力值",
  ["tj313__zhongliu_hp"] = "令一名角色将体力值调整至其手牌数",
  ["#tj313__zhongliu-hand"] = "中流：令一名角色将手牌调整至其体力值",
  ["#tj313__zhongliu-hp"] = "中流：令一名角色将体力值调整至其手牌数",
}

local family = { "wangyun", "wangling", "wanghun", "wanglun", "wangguang", "wangmingshan", "wangchang", "wangshen" }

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

--- 本回合在摸牌阶段外获得过手牌的同族角色
local function getMembers(player)
  local room = player.room
  local got = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    local phase = e:findParent(GameEvent.Phase, true)
    if phase and phase.data.phase == Player.Draw then return false end
    for _, move in ipairs(e.data) do
      if move.to and move.toArea == Card.PlayerHand and #move.moveInfo > 0 then
        table.insertIfNeed(got, move.to)
      end
    end
    return false
  end, Player.HistoryTurn)
  return table.filter(room:getAlivePlayers(), function(p)
    return table.contains(got, p) and isFamily(player, p)
  end)
end

local function choicesLeft(player)
  local used = player:getTableMark("tj313__zhongliu-round")
  return table.filter({ "tj313__zhongliu_hand", "tj313__zhongliu_hp" }, function(c)
    return not table.contains(used, c)
  end)
end

zhongliu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhongliu.name) and #choicesLeft(player) > 0 and #getMembers(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(getMembers(player)) do
      local left = choicesLeft(player)
      if #left == 0 or player.dead then break end
      if not p.dead then
        local choices = table.simpleClone(left)
        table.insert(choices, "Cancel")
        local choice = room:askToChoice(p, {
          choices = choices,
          all_choices = { "tj313__zhongliu_hand", "tj313__zhongliu_hp", "Cancel" },
          skill_name = zhongliu.name,
          prompt = "#tj313__zhongliu-choice:" .. player.id,
        })
        if choice ~= "Cancel" then
          local to = room:askToChoosePlayers(p, {
            targets = room:getAlivePlayers(),
            min_num = 1,
            max_num = 1,
            skill_name = zhongliu.name,
            prompt = choice == "tj313__zhongliu_hand" and "#tj313__zhongliu-hand" or "#tj313__zhongliu-hp",
            cancelable = true,
          })[1]
          if to then
            room:addTableMark(player, "tj313__zhongliu-round", choice)
            room:doIndicate(p, { to })
            if choice == "tj313__zhongliu_hand" then
              local n = to:getHandcardNum() - math.max(to.hp, 0)
              if n > 0 then
                room:askToDiscard(to, {
                  min_num = n,
                  max_num = n,
                  include_equip = false,
                  skill_name = zhongliu.name,
                  cancelable = false,
                })
              elseif n < 0 then
                to:drawCards(-n, zhongliu.name)
              end
            else
              local n = math.min(to:getHandcardNum(), to.maxHp) - to.hp
              if n > 0 then
                room:recover{
                  who = to,
                  num = n,
                  recoverBy = p,
                  skillName = zhongliu.name,
                }
              elseif n < 0 then
                room:loseHp(to, -n, zhongliu.name)
              end
            end
          end
        end
      end
    end
  end,
})

-- AI：对每名角色推演两项的结果，选收益最高的一项和角色；都不划算就取消
local function zlValue(ai, choice, to)
  return ai:getBenefitOfEvents(function(logic)
    if choice == "tj313__zhongliu_hand" then
      local n = to:getHandcardNum() - math.max(to.hp, 0)
      if n > 0 then
        logic:throwCard(table.slice(to:getCardIds("h"), 1, n + 1), zhongliu.name, to, to)
      elseif n < 0 then
        logic:drawCards(to, -n, zhongliu.name)
      end
    else
      local n = math.min(to:getHandcardNum(), to.maxHp) - to.hp
      if n > 0 then
        logic:recover { who = to, num = n, recoverBy = ai.player, skillName = zhongliu.name }
      elseif n < 0 then
        logic:loseHp(to, -n, zhongliu.name)
      end
    end
  end)
end

local function zlBest(ai, choice, targets)
  local best, best_val = nil, 0
  for _, p in ipairs(targets) do
    local v = zlValue(ai, choice, p)
    if v > best_val then best, best_val = p, v end
  end
  return best, best_val
end

zhongliu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local pick, val = "Cancel", 0
    for _, c in ipairs(ai.data[1]) do
      if c ~= "Cancel" then
        local _, v = zlBest(ai, c, ai.room.alive_players)
        if v > val then pick, val = c, v end
      end
    end
    return { pick }, val
  end,
})

zhongliu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local choice = ai.data[2] == "#tj313__zhongliu-hp" and "tj313__zhongliu_hp" or "tj313__zhongliu_hand"
    local p, v = zlBest(ai, choice, ai:getEnabledTargets())
    if not p then return {}, 0 end
    return { p }, v
  end,
})

return zhongliu
