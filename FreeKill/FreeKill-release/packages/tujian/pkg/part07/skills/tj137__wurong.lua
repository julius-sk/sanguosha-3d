-- General: 张嶷 (tj137__zhangyi) / Skill: 怃戎 (tj137__wurong)
-- 图鉴原创（官方「怃戎」是各展示一张牌，文字完全不同）；明置用公共机制 @@tj_shown-inhand
local wurong = fk.CreateSkill{
  name = "tj137__wurong",
}

Fk:loadTranslationTable{
  ["tj137__wurong"] = "怃戎",
  [":tj137__wurong"] = "出牌阶段限一次，你暗置X张手牌，令一名其他角色明置X张手牌。然后你选择一项： ①用X张任意暗置手牌与其因此法明置的手牌进行X次石头剪刀布游戏；②用X张以此法暗置的手牌与其因此法明置的手牌进行X次你后手的石头剪刀布游戏（【杀】对应剪刀，【闪】对应石头，非【杀】非【闪】对应布），然后你对该角色造成你获胜次数的伤害且将这些牌均暗置。（X为双方当前体力值和手牌数的最小值）",

  ["#tj137__wurong"] = "怃戎：选择一名其他角色，你暗置X张手牌，其明置X张手牌，然后进行X次石头剪刀布",
  ["#tj137__wurong-hide"] = "怃戎：选择%arg张手牌暗置",
  ["#tj137__wurong-show"] = "怃戎：选择%arg张手牌明置（【杀】剪刀，【闪】石头，其他牌布）",
  ["tj137__wurong_any"] = "用任意暗置手牌，与其明置牌随机配对",
  ["tj137__wurong_hidden"] = "用刚才暗置的牌，逐张后手应对",
  ["#tj137__wurong-any"] = "怃戎：选择%arg张暗置手牌参加石头剪刀布（将与对方明置牌随机配对）",
  ["#tj137__wurong-reply"] = "怃戎：选择一张牌应对 %arg（【杀】剪刀，【闪】石头，其他牌布）",
  ["#tj137__wurong_log"] = "%from 的 %arg 对 %to 的 %arg2：%arg3",
  ["tj137__wurong_win"] = "胜",
  ["tj137__wurong_lose"] = "负",
  ["tj137__wurong_draw"] = "平",
  ["@@tj_shown-inhand"] = "明置",
}

local SHOWN = "@@tj_shown-inhand"

local function calcX(player, to)
  return math.min(player.hp, to.hp, player:getHandcardNum(), to:getHandcardNum())
end

-- 0 剪刀（杀） 1 石头（闪） 2 布（其他）
local function gesture(id)
  local name = Fk:getCardById(id).trueName
  if name == "slash" then return 0 elseif name == "jink" then return 1 end
  return 2
end

-- 返回 1 胜 / 0 平 / -1 负
local function judge(mine, theirs)
  local a, b = gesture(mine), gesture(theirs)
  if a == b then return 0 end
  -- 石头(1)胜剪刀(0)，布(2)胜石头(1)，剪刀(0)胜布(2)
  if (a - b) % 3 == 1 then return 1 end
  return -1
end

wurong:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj137__wurong",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wurong.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and calcX(player, to_select) > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local x = calcX(player, to)
    if x < 1 then return end
    local hidden = room:askToCards(player, {
      min_num = x, max_num = x, include_equip = false,
      skill_name = wurong.name, prompt = "#tj137__wurong-hide:::" .. x, cancelable = false,
    })
    for _, id in ipairs(hidden) do
      room:setCardMark(Fk:getCardById(id), SHOWN, 0)
    end
    if to.dead or to:getHandcardNum() < x then return end
    local shown = room:askToCards(to, {
      min_num = x, max_num = x, include_equip = false,
      skill_name = wurong.name, prompt = "#tj137__wurong-show:::" .. x, cancelable = false,
    })
    for _, id in ipairs(shown) do
      room:setCardMark(Fk:getCardById(id), SHOWN, 1)
    end
    to:showCards(shown)
    if player.dead then return end

    local choice = room:askToChoice(player, {
      choices = { "tj137__wurong_any", "tj137__wurong_hidden" },
      skill_name = wurong.name,
    })
    local pairs_ = {} -- { mine, theirs }
    if choice == "tj137__wurong_any" then
      local pool = table.filter(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(SHOWN) == 0
      end)
      local n = math.min(x, #pool)
      if n > 0 then
        local mine = room:askToCards(player, {
          min_num = n, max_num = n, include_equip = false,
          pattern = tostring(Exppattern{ id = pool }),
          skill_name = wurong.name, prompt = "#tj137__wurong-any:::" .. n, cancelable = false,
        })
        local theirs = table.simpleClone(shown)
        table.shuffle(theirs)
        for i, id in ipairs(mine) do
          table.insert(pairs_, { id, theirs[i] })
        end
      end
    else
      local pool = table.filter(hidden, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
      for _, tid in ipairs(shown) do
        if #pool == 0 then break end
        local mine = room:askToCards(player, {
          min_num = 1, max_num = 1, include_equip = false,
          pattern = tostring(Exppattern{ id = pool }),
          skill_name = wurong.name,
          prompt = "#tj137__wurong-reply:::" .. Fk:getCardById(tid):toLogString(), cancelable = false,
        })
        table.removeOne(pool, mine[1])
        table.insert(pairs_, { mine[1], tid })
      end
    end

    local wins = 0
    for _, pr in ipairs(pairs_) do
      local r = judge(pr[1], pr[2])
      if r == 1 then wins = wins + 1 end
      room:sendLog{
        type = "#tj137__wurong_log",
        from = player.id,
        to = { to.id },
        arg = Fk:getCardById(pr[1]):toLogString(),
        arg2 = Fk:getCardById(pr[2]):toLogString(),
        arg3 = r == 1 and "tj137__wurong_win" or (r == 0 and "tj137__wurong_draw" or "tj137__wurong_lose"),
        toast = true,
      }
    end
    if wins > 0 and not to.dead then
      room:damage{ from = player, to = to, damage = wins, skillName = wurong.name }
    end
    -- 这些牌均暗置
    for _, id in ipairs(shown) do
      if room:getCardOwner(id) == to and room:getCardArea(id) == Card.PlayerHand then
        room:setCardMark(Fk:getCardById(id), SHOWN, 0)
      end
    end
  end,
})

-- AI (batch3): target an enemy; always pick the "any hidden cards, random pairing" mode and play the hidden cards with
-- the best odds against the cards the target revealed (杀=剪刀, 闪=石头, 其他=布).
local wurongTarget = {}
local function gesture(id)
  local name = Fk:getCardById(id).trueName
  if name == "slash" then return 0 elseif name == "jink" then return 1 end
  return 2
end
wurong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local best, x = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = math.min(player.hp, p.hp, player:getHandcardNum(), p:getHandcardNum())
      if ai:isEnemy(p) and n > x then best, x = p, n end
    end
    if not best then return nil end
    wurongTarget[player.id] = best.id
    return { {}, { best } }, 50 * x
  end,
})
wurong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai) return { "tj137__wurong_any" }, 1 end,
})
wurong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local data = ai.data[4]
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local n = data.min_num or data.num or 1
    if not prompt:startsWith("#tj137__wurong-any") then
      if prompt:startsWith("#tj137__wurong-show") then return nil end
      return table.slice(cards, 1, n + 1), 1
    end
    local to = ai.room:getPlayerById(wurongTarget[ai.player.id] or -1)
    local count = { [0] = 0, [1] = 0, [2] = 0 }
    if to then
      for _, id in ipairs(to:getCardIds("h")) do
        if Fk:getCardById(id):getMark("@@tj_shown-inhand") ~= 0 then
          local g = gesture(id)
          count[g] = count[g] + 1
        end
      end
    end
    -- my gesture g beats their gesture (g - 1) % 3
    table.sort(cards, function(a, b)
      return count[(gesture(a) - 1) % 3] - count[(gesture(a) + 1) % 3] >
        count[(gesture(b) - 1) % 3] - count[(gesture(b) + 1) % 3]
    end)
    return table.slice(cards, 1, n + 1), 1
  end,
})

return wurong
