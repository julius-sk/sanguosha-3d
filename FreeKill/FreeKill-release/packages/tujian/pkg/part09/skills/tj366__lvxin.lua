-- General: 神华佗 (tj366__shenhuatuo) / Skill: 滤心
-- adapted from tenyear/pkg/tenyear_sp/skills/lvxin.lua
local lvxin = fk.CreateSkill {
  name = "tj366__lvxin",
}

Fk:loadTranslationTable{
  ["tj366__lvxin"] = "滤心",
  [":tj366__lvxin"] = "出牌阶段限一次，你可以交给一名其他角色1张手牌，然后你选择一项：1.令其摸X张牌；2.令其随机弃置X张手牌（X为游戏轮数且至多为5）。然后若其摸到/弃置了与你交给其的牌牌名相同的牌，该角色下次发动技能时回复/失去1点体力。",

  ["#tj366__lvxin"] = "滤心：你可以交给一名角色一张牌，令其摸牌或弃牌",
  ["#tj366__lvxin-choice"] = "滤心：选择令 %dest 执行的一项",
  ["tj366__lvxin_draw"] = "摸%arg张牌，下次发动技能时可能回复体力",
  ["tj366__lvxin_discard"] = "随机弃置%arg张手牌，下次发动技能时可能失去体力",
  ["@@tj366__lvxin_loseHp"] = "滤心 失去体力",
  ["@@tj366__lvxin_recover"] = "滤心 回复体力",

}

lvxin:addEffect("active", {
  anim_type = "control",
  prompt = "#tj366__lvxin",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(lvxin.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]

    room:obtainCard(target, effect.cards, false, fk.ReasonGive, player, lvxin.name)
    local num = math.min(5, room:getBanner("RoundCount"))
    local choice = room:askToChoice(player, {
      choices = { "tj366__lvxin_draw:::" .. num, "tj366__lvxin_discard:::" .. num },
      skill_name = lvxin.name,
      prompt = "#tj366__lvxin-choice::" .. target.id,
    })
    if choice:startsWith("tj366__lvxin_discard") then
      local cards = table.filter(target:getCardIds("h"), function(id) return not target:prohibitDiscard(id) end)
      if #cards == 0 then return end
      cards = room:tableRandomPick(cards, num)

      local yes = table.find(cards, function(id)
        return Fk:getCardById(id).trueName == Fk:getCardById(effect.cards[1]).trueName
      end)
      room:throwCard(cards, lvxin.name, target, target)
      if yes and not target.dead then
        room:setPlayerMark(target, "@@tj366__lvxin_loseHp", 1)
      end
    else
      local cards = target:drawCards(num, lvxin.name)
      if table.find(cards, function(id)
        return Fk:getCardById(id).trueName == Fk:getCardById(effect.cards[1]).trueName
      end) and not target.dead then
        room:setPlayerMark(target, "@@tj366__lvxin_recover", 1)
      end
    end
  end,
})

lvxin:addEffect(fk.SkillEffect, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      data.skill:isPlayerSkill(target) and target:hasSkill(data.skill:getSkeleton().name, true, true) and
      (target:getMark("@@tj366__lvxin_loseHp") ~= 0 or target:getMark("@@tj366__lvxin_recover") ~= 0)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local costData = {}
    if target:getMark("@@tj366__lvxin_recover") > 0 then
      room:setPlayerMark(target, "@@tj366__lvxin_recover", 0)
      table.insert(costData, "tj366__lvxin_recover")
    end
    if target:getMark("@@tj366__lvxin_loseHp") > 0 then
      room:setPlayerMark(target, "@@tj366__lvxin_loseHp", 0)
      table.insert(costData, "tj366__lvxin_loseHp")
    end

    event:setCostData(self, { effect = costData })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local effect = event:getCostData(self).effect
    if table.contains(effect, "tj366__lvxin_recover") then
      room:recover{
        who = target,
        num = 1,
        skillName = lvxin.name,
      }
    end
    if table.contains(effect, "tj366__lvxin_loseHp") then
      room:loseHp(target, 1, lvxin.name)
    end
  end,
})

-- AI: give my cheapest hand card to a friend (it draws X = round, max 5); from round 3 on, an enemy holding
-- at least X cards may be better (it randomly discards X). Choice follows the target's side.
lvxin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    local x = math.min(5, ai.room:getBanner("RoundCount") or 1)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v
      if ai:isFriend(p) then
        v = 20 * (x + 1) - (p:getHandcardNum() > 4 and 20 or 0)
      else
        v = x >= 3 and 20 * (math.min(x, p:getHandcardNum() + 1) - 1) or 0
      end
      if v > best_v then best, best_v = p, v end
    end
    if not best then return end
    return { { cards[1] }, { best } }, best_v
  end,
})
lvxin:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local id = tonumber(((ai.data[6] or ""):split(":"))[3] or "")
    local to = id and ai.room:getPlayerById(id)
    local want = (to and ai:isFriend(to)) and "tj366__lvxin_draw" or "tj366__lvxin_discard"
    for _, c in ipairs(choices) do
      if c:startsWith(want) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return lvxin
