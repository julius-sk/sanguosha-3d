-- General: 张鲁 (tj311__zhanglu) / Skill: 米道 (tj311__midao)
-- original。领域（domain）用 pkg/domain_util.lua；「米」占装备栏 / 判定区的做法见 pkg/part10/mi_util.lua
-- （装备栏：tenyear 崔令仪「华裳」；判定区：utility 包「蓄谋」，GPL-3.0）。
-- 取舍：
--   * ①五张基本牌从牌堆随机取，直接放到空位（不经过手牌），每张由你选位置；「补至5张」同样从牌堆随机取基本牌。
--   * 判定区的「空位」按 3 个算；「米」占着判定区的位置时并不阻止延时锦囊置入（牌面没说，未实现）。
--   * ②「受到的伤害至多为1」在受到伤害时把伤害值压到 1；「弃置大于一张牌时改为随机弃置其中一张」对领域内角色的
--     每一次弃置都生效（弃牌阶段、技能的弃牌代价、被别人弃置都算），其余的牌留在原处。
--   * ③由你选给哪一张「米」；④其可以交出手牌或装备区里的一张基本牌，放的位置由你选；没有空位或其不交则失去体力。
local midao = fk.CreateSkill {
  name = "tj311__midao",
}

Fk:loadTranslationTable{
  ["tj311__midao"] = "米道",
  [":tj311__midao"] = "领域1。  ①游戏开始时，你从牌堆中获得五张基本牌，并将它们置于你的判定区或装备区的任意空位，称为“米”（“米”占据该位置，无装备或判定效果）。每轮结束时，你可以将你场上的“米”补至5张。   ②锁定技，若你场上有“米”，领域内的角色受到的伤害至多为1且弃置大于一张牌时改为随机弃置其中一张牌。   ③当领域内的角色受到伤害后，你可以令其获得一张“米”。   ④当你造成伤害后，你可以令受伤角色选择一项：将一张基本牌置于你判定区或装备区的一个空位，称为“米”；或失去1点体力。",

  ["#tj311__midao-slot"] = "米道：将%arg置于哪个空位？",
  ["#tj311__midao-refill"] = "米道：你可以将场上的“米”补至5张",
  ["#tj311__midao-give"] = "米道：你可以令 %dest 获得一张“米”",
  ["#tj311__midao-ask"] = "米道：你可以令 %dest 选择：将一张基本牌置为你的“米”，或失去1点体力",
  ["#tj311__midao-put"] = "米道：将一张基本牌交给 %src 作为“米”，否则你失去1点体力",
  ["tj311_mi_pile"] = "米",
}

local D = require "packages.tujian.pkg.domain_util"
local M = require "packages.tujian.pkg.part10.mi_util"
local X = 1

--- 从牌堆随机取 n 张基本牌放到空位，每张问一次位置
---@param player ServerPlayer
---@param n integer
local function fill(player, n)
  local room = player.room
  n = math.min(n, #M.emptySlots(player))
  if n <= 0 then return end
  local ids = room:getCardsFromPileByRule(".|.|.|.|.|basic", n, "drawPile")
  if #ids == 0 then return end
  local empty = M.emptySlots(player)
  local slots = {}
  for _, id in ipairs(ids) do
    local choices = {}
    for _, s in ipairs(empty) do table.insertIfNeed(choices, s) end
    local slot = choices[1]
    if #choices > 1 then
      slot = room:askToChoice(player, {
        choices = choices,
        skill_name = midao.name,
        prompt = "#tj311__midao-slot:::" .. Fk:getCardById(id):toLogString(),
      })
    end
    table.insert(slots, slot)
    table.removeOne(empty, slot)
  end
  M.put(player, ids, midao.name, slots)
end

-- ①游戏开始时
midao:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(midao.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    fill(player, 5)
  end,
})

-- ①每轮结束时
midao:addEffect(fk.RoundEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(midao.name) and #M.rice(player) < 5 and #M.emptySlots(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = midao.name, prompt = "#tj311__midao-refill" })
  end,
  on_use = function(self, event, target, player, data)
    fill(player, 5 - #M.rice(player))
  end,
})

-- ②受到的伤害至多为1
midao:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(midao.name) and #M.rice(player) > 0 and data.damage > 1 and
      D.inDomain(player, target, X)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1 - data.damage)
  end,
})

-- ②弃置大于一张牌时改为随机弃置其中一张（角色死亡时弃掉所有牌不算）
midao:addEffect(fk.BeforeCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not (player:hasSkill(midao.name) and #M.rice(player) > 0) then return false end
    local count = {}
    for _, move in ipairs(data) do
      if move.from and not move.from.dead and move.moveReason == fk.ReasonDiscard and D.inDomain(player, move.from, X) then
        count[move.from] = (count[move.from] or 0) + #move.moveInfo
        if count[move.from] > 1 then return true end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local by_player = {}
    for _, move in ipairs(data) do
      if move.from and not move.from.dead and move.moveReason == fk.ReasonDiscard and D.inDomain(player, move.from, X) then
        by_player[move.from] = by_player[move.from] or {}
        for _, info in ipairs(move.moveInfo) do
          table.insert(by_player[move.from], info.cardId)
        end
      end
    end
    local cancel = {}
    for _, ids in pairs(by_player) do
      if #ids > 1 then
        local keep = table.random(ids)
        for _, id in ipairs(ids) do
          if id ~= keep then table.insert(cancel, id) end
        end
      end
    end
    if #cancel > 0 then
      room:cancelMove(data, cancel)
    end
  end,
})

-- ③当领域内的角色受到伤害后
midao:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(midao.name) and not target.dead and #M.rice(player) > 0 and
      D.inDomain(player, target, X)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = midao.name,
      prompt = "#tj311__midao-give::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local rice = M.rice(player)
    if #rice == 0 then return end
    local id = rice[1]
    if #rice > 1 then
      id = room:askToChooseCard(player, {
        target = player,
        flag = { card_data = { { "tj311_mi_pile", rice } } },
        skill_name = midao.name,
      }) or rice[1]
    end
    room:obtainCard(target, id, true, fk.ReasonJustMove, target, midao.name)
  end,
})

-- ④当你造成伤害后
midao:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(midao.name) and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = midao.name,
      prompt = "#tj311__midao-ask::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local cards = {}
    if #M.emptySlots(player) > 0 then
      local basics = table.filter(to:getCardIds("he"), function(id)
        return Fk:getCardById(id).type == Card.TypeBasic and not table.contains(M.rice(to), id)
      end)
      if #basics > 0 then
        cards = room:askToCards(to, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          pattern = tostring(Exppattern{ id = basics }),
          skill_name = midao.name,
          prompt = "#tj311__midao-put:" .. player.id,
          cancelable = true,
        })
      end
    end
    if #cards > 0 then
      local slot = M.askSlot(player, player, midao.name, "#tj311__midao-slot:::" .. Fk:getCardById(cards[1]):toLogString())
      M.put(player, cards, midao.name, { slot }, to)
    else
      room:loseHp(to, 1, midao.name)
    end
  end,
})

-- 「米」离开装备区 / 判定区后清掉记录
midao:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return #player:getTableMark(M.MARK) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    M.cleanup(player)
  end,
})

-- 判定区的 3 个普通空位被「米」和延时锦囊占满后，延时锦囊不能再对其使用（蓄谋不受影响）
midao:addEffect("prohibit", {
  global = true,
  is_prohibited = function(self, from, to, card)
    return card and card.sub_type == Card.SubtypeDelayedTrick and to:getMark(M.MARK) ~= 0 and
      #M.rice(to) > 0 and M.judgeUsed(to) >= M.JUDGE_CAP
  end,
})

-- AI：补“米”总是发动；③ 只给友方“米”，且自己留 ≥ 2 张（“米”在才有减伤）；④ 受伤者是敌人时发动。
midao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or prompt:startsWith("#tj311__midao-refill") then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or 0)
    if not to then return false end
    if prompt:startsWith("#tj311__midao-give") then return ai:isFriend(to) and #M.rice(ai.player) >= 3 end
    return ai:isEnemy(to)
  end,
})
-- 被要求「放一张基本牌作米，否则失去 1 点体力」：体力 ≤ 2 或有不太值钱的基本牌就给牌（不给【桃】）。
midao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= self.skill_name then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 and ai.player.hp <= 1 then cards = ai:getEnabledCards() end
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return midao
