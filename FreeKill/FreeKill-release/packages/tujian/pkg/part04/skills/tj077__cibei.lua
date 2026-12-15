-- General: 韩龙 (tj077__hanlong) / Skill: 刺北
-- 原创实现。判断：
--   * 你使用的非“刺”牌造成伤害 → 目标是受伤角色；其他角色使用的非“刺”牌造成伤害 → 目标是伤害来源；
--   * 声明大：判定点数 > 此牌点数；声明小：判定点数 < 此牌点数（虚拟牌没有点数时按 0）；
--   * 「使用一张刺牌」：从“刺”中选一张，可以按原牌名使用，也可以按潜行③的花色当属性【杀】使用（同乐曹植【赋乐】，
--     用户 2026-12-12 裁定），目标须为该角色，无距离、次数限制；
--   * 此【杀】造成伤害后，你可以摸两张牌，然后将一名角色区域内的一张牌置入“刺”。
local cibei = fk.CreateSkill {
  name = "tj077__cibei",
}

Fk:loadTranslationTable{
  ["tj077__cibei"] = "刺北",
  [":tj077__cibei"] = "当你 / 一名其他角色使用非“刺”牌造成伤害后，你可以声明大 \\ 小，并进行一次判定，若判定牌的点数大于 \\ 小于此非“刺”牌的点数，你可以对伤害对象 / 伤害来源使用一张“刺”牌，如果该“刺”牌造成伤害，你可以摸两张牌然后将一名角色区域内的一张牌置于你的“刺”牌中。",

  ["tj077__cibei_big"] = "大",
  ["tj077__cibei_small"] = "小",
  ["#tj077__cibei-invoke"] = "刺北：声明大或小并判定（比较点数 %arg），成功则可对 %dest 使用一张“刺”",
  ["#tj077__cibei-use"] = "刺北：你可以选择一张“刺”，当属性【杀】对 %dest 使用",
  ["#tj077__cibei-name"] = "刺北：选择这张“刺”对 %dest 使用时的牌名",
  ["#tj077__cibei-sub"] = "刺北：为对 %dest 使用的【%arg】选择副目标",
  ["#tj077__cibei-draw"] = "刺北：你可以摸两张牌，然后将一名角色区域内的一张牌置入“刺”",
  ["#tj077__cibei-put"] = "刺北：选择一名角色，将其区域内的一张牌置入“刺”",
}

local PILE = "tj077__ci"

local function slashNameOf(suit)
  local name = ({ [Card.Spade] = "thunder__slash", [Card.Heart] = "fire__slash",
    [Card.Club] = "ice__slash", [Card.Diamond] = "tj_poison__slash" })[suit]
  return name and Fk.all_card_types[name] and name or "slash"
end

cibei:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(cibei.name) or #player:getPile(PILE) == 0 or not data.card or not data.from then
      return false
    end
    if table.contains(data.card.skillNames, cibei.name) then return false end
    local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if not use or use.data.from ~= data.from then return false end
    local to = data.from == player and data.to or data.from
    return to and not to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local to = data.from == player and data.to or data.from
    local choice = player.room:askToChoice(player, {
      choices = { "tj077__cibei_big", "tj077__cibei_small", "Cancel" },
      skill_name = cibei.name,
      prompt = "#tj077__cibei-invoke::" .. to.id .. ":" .. math.max(data.card.number, 0),
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    local num = math.max(data.card.number, 0)
    local judge = {
      who = player,
      reason = cibei.name,
      pattern = dat.choice == "tj077__cibei_big" and (".|" .. math.min(num + 1, 14) .. "~13") or
        (".|1~" .. math.max(num - 1, 0)),
    }
    room:judge(judge)
    if not judge.card or player.dead or to.dead or #player:getPile(PILE) == 0 then return end
    local jn = judge.card.number
    local ok = dat.choice == "tj077__cibei_big" and jn > num or (dat.choice == "tj077__cibei_small" and jn < num)
    if not ok then return end
    local ids = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      pattern = ".|.|.|" .. PILE,
      expand_pile = PILE,
      include_equip = false,
      skill_name = cibei.name,
      prompt = "#tj077__cibei-use::" .. to.id,
      cancelable = true,
    })
    if #ids == 0 then return end
    -- 同乐曹植【赋乐】：“刺”可以按原牌名使用，也可以当对应属性的【杀】使用，目标须为该角色
    local orig = Fk:getCardById(ids[1])
    local cands = {}
    local mod_extra = { bypass_distances = true, bypass_times = true }
    -- 需要副目标的牌（如【借刀杀人】）：该角色为主目标，副目标须另选；无合法副目标则不能按此牌名使用
    local subTargetsOf = function(c)
      local n = c.skill:getMinTargetNum(player) or 0
      if n < 2 then return nil end
      return table.filter(room:getAlivePlayers(), function(p)
        return p ~= to and c.skill:modTargetFilter(player, p, { to }, c, mod_extra)
      end)
    end
    for _, name in ipairs{ orig.name, slashNameOf(orig.suit) } do
      if not table.find(cands, function(x) return x.name == name end) then
        local c = Fk:cloneCard(name)
        c.skillName = cibei.name
        c:addSubcard(ids[1])
        if not player:prohibitUse(c) and not player:isProhibited(to, c) and
          c.skill:modTargetFilter(player, to, {}, c, mod_extra) then
          local subs = subTargetsOf(c)
          if subs == nil or #subs > 0 then
            table.insert(cands, c)
          end
        end
      end
    end
    if #cands == 0 then return end
    local c = cands[1]
    if #cands > 1 then
      local choice = room:askToChoice(player, {
        choices = table.map(cands, function(x) return x.name end),
        skill_name = cibei.name,
        prompt = "#tj077__cibei-name::" .. to.id,
      })
      c = table.find(cands, function(x) return x.name == choice end) or c
    end
    local tos = { to }
    local subs = subTargetsOf(c)
    if subs then
      local victim = room:askToChoosePlayers(player, {
        targets = subs,
        min_num = 1,
        max_num = 1,
        skill_name = cibei.name,
        prompt = "#tj077__cibei-sub::" .. to.id .. ":" .. c.name,
        cancelable = false,
      })[1] or subs[1]
      table.insert(tos, victim)
    end
    local flag = {}
    room:useCard{ from = player, tos = tos, card = c, extraUse = true, extra_data = { tj077__cibei = flag } }
    if player.dead or not flag.hit then return end
    if not room:askToSkillInvoke(player, { skill_name = cibei.name, prompt = "#tj077__cibei-draw" }) then return end
    player:drawCards(2, cibei.name)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p) return not p:isAllNude() end)
    if #targets == 0 then return end
    local p = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = cibei.name,
      prompt = "#tj077__cibei-put",
      cancelable = false,
    })[1]
    if not p then return end
    local id = room:askToChooseCard(player, { target = p, flag = "hej", skill_name = cibei.name })
    player:addToPile(PILE, id, true, cibei.name)
  end,
})

-- 记录“刺”杀是否造成了伤害（extra_data 的表按引用共享）
cibei:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card and table.contains(data.card.skillNames, cibei.name)
  end,
  on_refresh = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if e and e.data.extra_data and e.data.extra_data.tj077__cibei then
      e.data.extra_data.tj077__cibei.hit = true
    end
  end,
})

-- AI：只对敌人发动，且“刺”至少两张（留一张保住属性伤害免疫）；点数≥7猜小，否则猜大；
-- 用“刺”时优先当属性杀；摸牌总是摸；选角色优先敌人
cibei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local prompt = ai.data[6] or ""
    if prompt:startsWith("#tj077__cibei-invoke") then
      local parts = prompt:split(":")
      local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
      if not (to and ai:isEnemy(to)) or #ai.player:getPile(PILE) < 2 then return { "Cancel" }, 0 end
      return { (tonumber(parts[4]) or 0) >= 7 and "tj077__cibei_small" or "tj077__cibei_big" }, 1
    end
    local slash = table.find(choices, function(c) return c:endsWith("slash") end)
    return { slash or choices[1] }, 1
  end,
})
cibei:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    return { cards[1] }, 1
  end,
})
cibei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
cibei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ts = ai:getEnabledTargets()
    local to = table.find(ts, function(p) return ai:isEnemy(p) and not p:isNude() end)
      or table.find(ts, function(p) return ai:isEnemy(p) end)
      or table.find(ts, function(p) return not ai:isFriend(p) end) or ts[1]
    return { to }, 1
  end,
})

return cibei
