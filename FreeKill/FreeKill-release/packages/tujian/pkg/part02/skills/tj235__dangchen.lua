-- General: 贺齐 (tj235__heqi) / Skill: 荡尘 (tj235__dangchen), derived skill of 绮胄 (tj235__qizhou)
-- adapted from tenyear/pkg/tenyear_star/skills/dangchen.lua (FreeKill community package, GPL-3.0)
local dangchen = fk.CreateSkill {
  name = "tj235__dangchen",
}

Fk:loadTranslationTable{
  ["tj235__dangchen"] = "荡尘",
  [":tj235__dangchen"] = "出牌阶段开始时，你可以令一名其他角色交给你至少一张牌，然后你可以弃置等量的牌，若你弃置了牌，本阶段【杀】或普通锦囊牌指定"..
  "其为目标后，你可以进行判定，若判定结果点数为X的倍数，此牌额外结算一次效果。（X为弃牌数）",

  ["#tj235__dangchen-choose"] = "荡尘：你可以令一名角色交给你至少一张牌",
  ["#tj235__dangchen-give"] = "荡尘：请交给 %src 至少一张牌",
  ["#tj235__dangchen-discard"] = "荡尘：你可以弃置%arg张牌，令你本阶段对 %dest 使用的【杀】或普通锦囊牌可能额外结算一次",
  ["@tj235__dangchen-phase"] = "荡尘",
  ["#tj235__dangchen-invoke"] = "荡尘：是否进行判定？若为%arg的倍数，此%arg2额外结算一次",

}

dangchen:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dangchen.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = dangchen.name,
      prompt = "#tj235__dangchen-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = room:askToCards(to, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = dangchen.name,
      prompt = "#tj235__dangchen-give:"..player.id,
      cancelable = false,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, dangchen.name, nil, false, to)
    if not player.dead and not player:isNude() then
      cards = room:askToDiscard(player, {
        min_num = #cards,
        max_num = #cards,
        include_equip = true,
        skill_name = dangchen.name,
        prompt = "#tj235__dangchen-discard::"..to.id..":"..#cards,
        cancelable = true,
      })
      if #cards > 0 and not player.dead and not to.dead then
        room:setPlayerMark(to, "@tj235__dangchen-phase", #cards)
      end
    end
  end,
})
dangchen:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(dangchen.name, Player.HistoryPhase) > 0 and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      data.to:getMark("@tj235__dangchen-phase") > 0 and not player.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = dangchen.name,
      prompt = "#tj235__dangchen-invoke:::"..data.to:getMark("@tj235__dangchen-phase")..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local numbers = {}
    for i = 1, 13, 1 do
      if i % data.to:getMark("@tj235__dangchen-phase") == 0 then
        table.insert(numbers, tostring(i))
      end
    end
    local judge = {
      who = player,
      reason = dangchen.name,
      pattern = ".|"..table.concat(numbers, ","),
    }
    room:judge(judge) ---@cast judge JudgeData
    if judge:matchPattern() then
      data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
    end
  end,
})

-- AI: pick an enemy; the giver hands over one cheap card; then discard just as many so X stays small
-- (X = 1 makes the judge always succeed); extra effect on that enemy.
dangchen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > best_n then best, best_n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
dangchen:addAI(Fk.Ltk.AI.newCardsStrategy {   -- the chosen player gives cards
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= dangchen.name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
dangchen:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= dangchen.name then return nil end
    local n = data.min_num or 1
    if n > 2 then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return name ~= "peach" and name ~= "slash"
    end)
    if #cards < n then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, n + 1), 1
  end,
})
dangchen:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return dangchen
