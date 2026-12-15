-- General: 孙瑜 (tj380__sunyu) / Skill: 设学 (tj380__shexue)
-- original（图鉴牌面与十周年「设学」不同；改点数的写法参考 tenyear/pkg/tenyear_sp/skills/juewu.lua, GPL-3.0）
-- 取舍：
--   * 「摸牌阶段外」看获得牌的角色当时是否处于自己的摸牌阶段；「单次获得」= 一次移动里进入其手牌的牌数。
--   * 「指定类型」由你指定（基本 / 锦囊 / 装备）。
--   * 「所有手牌的点数视为+1」= 你当时手里的每张牌各 +1（可叠加，至多到 K），牌离开手牌后失效；之后才拿到的牌不受影响。
--     其交给你牌、或你因其没有而摸牌，都算「因此技能获得牌」。
--   * 分发起始手牌不触发。
local shexue = fk.CreateSkill {
  name = "tj380__shexue",
}

Fk:loadTranslationTable{
  ["tj380__shexue"] = "设学",
  [":tj380__shexue"] = "每回合限一次，其他角色在摸牌阶段外单次获得牌数超过1时，你可令其交给你1张指定类型的手牌，若其没有此类型的手牌，你摸1张牌。你因此技能获得牌后所有手牌的点数视为+1（至多加至K）。",

  ["#tj380__shexue-invoke"] = "设学：你可以令 %dest 交给你一张你指定类别的手牌（其没有则你摸一张牌）",
  ["#tj380__shexue-type"] = "设学：指定一种类别",
  ["#tj380__shexue-give"] = "设学：请交给 %src 一张%arg",
  ["@tj380__shexue-inhand"] = "设学+",
}

local PLUS = "@tj380__shexue-inhand" -- 卡牌标记：点数加值

shexue:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  trigger_times = function(self, event, target, player, data)
    return 1
  end,
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(shexue.name) or player:usedSkillTimes(shexue.name, Player.HistoryTurn) > 0 then return false end
    -- 分发起始手牌不算「获得牌」
    if player.room.logic:getCurrentEvent():findParent(GameEvent.DrawInitial, true) then return false end
    local got = {}
    for _, move in ipairs(data) do
      if move.to and move.to ~= player and move.toArea == Card.PlayerHand and not move.to.dead and
        move.to.phase ~= Player.Draw then
        got[move.to] = (got[move.to] or 0) + #move.moveInfo
      end
    end
    local tos = {}
    for p, n in pairs(got) do
      if n > 1 then table.insert(tos, p) end
    end
    if #tos > 0 then
      player.room:sortByAction(tos)
      event:setCostData(self, { candidates = tos })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local candidates = event:getCostData(self).candidates
    local to
    if #candidates == 1 then
      if room:askToSkillInvoke(player, {
        skill_name = shexue.name,
        prompt = "#tj380__shexue-invoke::" .. candidates[1].id,
      }) then
        to = candidates[1]
      end
    else
      to = room:askToChoosePlayers(player, {
        targets = candidates,
        min_num = 1,
        max_num = 1,
        prompt = "#tj380__shexue-invoke",
        skill_name = shexue.name,
        cancelable = true,
      })[1]
    end
    if to then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local tp = room:askToChoice(player, {
      choices = { "basic", "trick", "equip" },
      skill_name = shexue.name,
      prompt = "#tj380__shexue-type",
    })
    local got = false
    local cards = table.filter(to:getCardIds("h"), function(id)
      return Fk:getCardById(id):getTypeString() == tp
    end)
    if #cards > 0 then
      local give = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        pattern = tostring(Exppattern{ id = cards }),
        skill_name = shexue.name,
        prompt = "#tj380__shexue-give:" .. player.id .. "::" .. tp,
        cancelable = false,
      })
      if #give == 0 then give = { cards[1] } end
      room:moveCardTo(give, Card.PlayerHand, player, fk.ReasonGive, shexue.name, nil, false, to)
      got = true
    else
      got = #player:drawCards(1, shexue.name) > 0
    end
    if got and not player.dead then
      for _, id in ipairs(player:getCardIds("h")) do
        local card = Fk:getCardById(id, true)
        room:setCardMark(card, PLUS, card:getMark(PLUS) + 1)
      end
      player:filterHandcards()
    end
  end,
})

shexue:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark(PLUS) > 0 and card.number > 0 and card.number < 13 and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, card.suit, math.min(13, card.number + card:getMark(PLUS)))
  end,
})

-- AI：对敌人发动（其交给我一张牌或我摸一张）；对友方只在其手牌 ≥ 5 时发动。
-- 类型：本次目标在选类型时拿不到，固定选最常见的「基本牌」（敌人多半有，须交一张）。
local function shexueOk(ai, p)
  return p and (ai:isEnemy(p) or (ai:isFriend(p) and p:getHandcardNum() >= 5))
end
shexue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    return shexueOk(ai, ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or 0)) and true or false
  end,
})
shexue:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    for _, p in ipairs(ai:getEnabledTargets()) do
      if shexueOk(ai, p) then return { p }, 1 end
    end
    return {}, 0
  end,
})
shexue:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return { table.contains(ai.data[1], "basic") and "basic" or ai.data[1][1] }, 1
  end,
})

return shexue
