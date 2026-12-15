-- General: 界贾诩 (tj279__jiejiaxu)
-- Skill: 帷幕 (tj279__weimu)
-- original；明置使用公共的明置机制（卡牌标记 @@tj_shown-inhand，见 pkg/cards/skills/tj_shown.lua），
-- 明置的牌持续对所有角色可见，直到离开手牌区。
local weimu = fk.CreateSkill {
  name = "tj279__weimu",
}

Fk:loadTranslationTable{
  ["tj279__weimu"] = "帷幕",
  [":tj279__weimu"] = "当你成为牌的目标时，若使用者：①无暗置手牌，你可令此牌无效；②有暗置手牌，你可令使用者与你同时明置至少一张牌。若两者有相同花色，你重铸你所有的明置牌或转移此牌的唯一目标（无视距离）。然后若两者花色完全相同，你可以将手牌补至体力上限或与使用者交换手牌。",

  ["@@tj_shown-inhand"] = "明置",
  ["#tj279__weimu-nullify"] = "帷幕：%src 没有暗置手牌，是否令%arg无效？",
  ["#tj279__weimu-show"] = "帷幕：%src 对你使用了%arg，是否令其与你同时明置至少一张手牌？",
  ["#tj279__weimu-ask"] = "帷幕：请明置至少一张手牌",
  ["tj279__weimu_recast"] = "重铸你所有的明置牌",
  ["tj279__weimu_transfer"] = "转移此牌的目标",
  ["#tj279__weimu-choice"] = "帷幕：请选择一项",
  ["#tj279__weimu-transfer"] = "帷幕：请选择一名角色，将%arg的目标转移给其",
  ["tj279__weimu_draw"] = "将手牌补至体力上限",
  ["tj279__weimu_swap"] = "与使用者交换手牌",
  ["#tj279__weimu-choice2"] = "帷幕：你可以选择一项",
}

local SHOWN = "@@tj_shown-inhand"

local function isShown(id)
  local card = Fk:getCardById(id)
  return card:getMark(SHOWN) ~= 0 or card:getMark("@@mobile_visible_card-inarea") ~= 0
end

---@param player Player
local function hiddenCards(player)
  return table.filter(player:getCardIds("h"), function (id)
    return not isShown(id)
  end)
end

local function suitSet(ids)
  local ret = {}
  for _, id in ipairs(ids) do
    table.insertIfNeed(ret, Fk:getCardById(id).suit)
  end
  return ret
end

weimu:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weimu.name) and not data.cancelled and
      data.from and data.from ~= player and not data.from.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if #hiddenCards(from) == 0 then
      if room:askToSkillInvoke(player, {
        skill_name = weimu.name,
        prompt = "#tj279__weimu-nullify:" .. from.id .. "::" .. data.card:toLogString(),
      }) then
        event:setCostData(self, { tos = { from }, choice = "nullify" })
        return true
      end
    else
      if room:askToSkillInvoke(player, {
        skill_name = weimu.name,
        prompt = "#tj279__weimu-show:" .. from.id .. "::" .. data.card:toLogString(),
      }) then
        event:setCostData(self, { tos = { from }, choice = "show" })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if event:getCostData(self).choice == "nullify" then
      data.use.nullified = true
      return
    end
    -- both reveal at least one hidden hand card at the same time
    local askers = table.filter({ from, player }, function (p)
      return not p.dead and #hiddenCards(p) > 0
    end)
    local shown = { [from] = {}, [player] = {} }
    if #askers > 0 then
      local result = room:askToJointCards(player, {
        players = askers,
        min_num = 1,
        max_num = 999,
        include_equip = false,
        skill_name = weimu.name,
        cancelable = false,
        pattern = tostring(Exppattern{ id = table.connect(hiddenCards(from), hiddenCards(player)) }),
        prompt = "#tj279__weimu-ask",
      })
      for _, p in ipairs(askers) do
        local ids = table.filter(result[p] or {}, function (id)
          return table.contains(p:getCardIds("h"), id)
        end)
        if #ids == 0 then
          ids = { table.random(hiddenCards(p)) }
        end
        shown[p] = ids
      end
      for _, p in ipairs(askers) do
        p:showCards(shown[p])
      end
      for _, p in ipairs(askers) do
        for _, id in ipairs(shown[p]) do
          if table.contains(p:getCardIds("h"), id) then
            room:setCardMark(Fk:getCardById(id), SHOWN, 1)
          end
        end
      end
    end
    if player.dead then return end
    local suits1, suits2 = suitSet(shown[from]), suitSet(shown[player])
    if not table.find(suits1, function (s)
      return table.contains(suits2, s)
    end) then return end
    -- recast all of your shown cards, or transfer the only target
    local my_shown = table.filter(player:getCardIds("h"), isShown)
    local others = {}
    if data:isOnlyTarget(player) then
      others = table.filter(room:getOtherPlayers(player, false), function (p)
        return p ~= from and not from:isProhibited(p, data.card)
      end)
    end
    local choices = {}
    if #my_shown > 0 then table.insert(choices, "tj279__weimu_recast") end
    if #others > 0 then table.insert(choices, "tj279__weimu_transfer") end
    if #choices > 0 then
      local choice = room:askToChoice(player, {
        choices = choices,
        all_choices = { "tj279__weimu_recast", "tj279__weimu_transfer" },
        skill_name = weimu.name,
        prompt = "#tj279__weimu-choice",
      })
      if choice == "tj279__weimu_transfer" and #others > 0 then
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = others,
          skill_name = weimu.name,
          prompt = "#tj279__weimu-transfer:::" .. data.card:toLogString(),
          cancelable = false,
        })
        local to = #tos > 0 and tos[1] or table.random(others)
        if data:cancelCurrentTarget() then
          data:addTarget(to)
        end
      elseif #my_shown > 0 then
        room:recastCard(my_shown, player, weimu.name)
      end
    end
    if player.dead then return end
    -- exactly the same set of suits
    if #suits1 ~= #suits2 or not table.every(suits1, function (s)
      return table.contains(suits2, s)
    end) then return end
    local choices2 = {}
    if player:getHandcardNum() < player.maxHp then table.insert(choices2, "tj279__weimu_draw") end
    if not from.dead and not (player:isKongcheng() and from:isKongcheng()) then
      table.insert(choices2, "tj279__weimu_swap")
    end
    if #choices2 == 0 then return end
    table.insert(choices2, "Cancel")
    local choice2 = room:askToChoice(player, {
      choices = choices2,
      all_choices = { "tj279__weimu_draw", "tj279__weimu_swap", "Cancel" },
      skill_name = weimu.name,
      prompt = "#tj279__weimu-choice2",
    })
    if choice2 == "tj279__weimu_draw" then
      player:drawCards(player.maxHp - player:getHandcardNum(), weimu.name)
    elseif choice2 == "tj279__weimu_swap" then
      room:swapAllCards(player, { player, from }, weimu.name)
    end
  end,
})

-- AI：只对敌人使用的牌发动。同花色后：场上有别的敌人就转移，否则重铸明置牌；花色完全相同时手牌比上限少就补牌，
-- 否则对方手牌比自己多两张以上就换牌，都不划算就取消。转移目标选体力最少的敌人（必须选时退而求其次）。
weimu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local from = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]))
    return from ~= nil and ai:isEnemy(from)
  end,
})
weimu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if table.contains(choices, "tj279__weimu_transfer") then
      local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      local from = e and e.data.from
      if table.find(ai.room:getOtherPlayers(player, false), function(p) return p ~= from and ai:isEnemy(p) end) then
        return { "tj279__weimu_transfer" }, 1
      end
    end
    if table.contains(choices, "tj279__weimu_recast") then return { "tj279__weimu_recast" }, 1 end
    if table.contains(choices, "tj279__weimu_draw") then return { "tj279__weimu_draw" }, 1 end
    if table.contains(choices, "tj279__weimu_swap") then
      local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      local from = e and e.data.from
      if from and from:getHandcardNum() >= player:getHandcardNum() + 2 then return { "tj279__weimu_swap" }, 1 end
    end
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[1] }, 0
  end,
})
weimu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, best = ai:getEnabledTargets(), nil
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    best = best or table.find(targets, function(p) return not ai:isFriend(p) end) or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return weimu
