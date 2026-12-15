-- General: 孙鸢 (tj379__sunyuan) / 飒影第 1 项分发给其他角色的技能 (tj379__saying&)
-- adapted from tenyear/pkg/tenyear_test/skills/zaozen_active.lua (GPL-3.0)
local saying_active = fk.CreateSkill {
  name = "tj379__saying&",
}

Fk:loadTranslationTable{
  ["tj379__saying&"] = "飒影",
  [":tj379__saying&"] = "你的回合内（每回合限一次），你可以弃置一张非基本牌，然后令孙鸢视为对一名其他角色使用一张【杀】，若此【杀】造成伤害，本回合其视为所有【杀】的使用者；若此【杀】未造成伤害，其视为对你依次使用两张【杀】。",

  ["#tj379__saying&"] = "飒影：弃置一张非基本牌，先选孙鸢，再选【杀】的目标，令孙鸢视为对其使用【杀】",
}

local MAIN = "tj379__saying"

---@param owner Player
local function available(owner)
  return owner:hasSkill(MAIN) and owner:getMark("tj379__saying1-turn") == 0
end

saying_active:addEffect("active", {
  mute = true,
  prompt = "#tj379__saying&",
  card_num = 1,
  target_num = 2,
  can_use = function(self, player)
    return Fk:currentRoom().current == player and table.find(Fk:currentRoom().alive_players, function (p)
      return p ~= player and available(p)
    end)
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected == 0 and Fk:getCardById(to_select).type ~= Card.TypeBasic and
      not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected)
    if #selected == 0 then
      return to_select ~= player and available(to_select)
    elseif #selected == 1 then
      return to_select ~= selected[1] and
        selected[1]:canUseTo(Fk:cloneCard("slash", nil, nil, MAIN), to_select, { bypass_distances = false, bypass_times = true })
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local to = effect.tos[2]
    room:notifySkillInvoked(target, MAIN, "offensive")
    target:broadcastSkillInvoke(MAIN)
    target:addSkillUseHistory(MAIN, 1)
    room:setPlayerMark(target, "tj379__saying1-turn", 1)
    room:throwCard(effect.cards, MAIN, player, player)
    if to.dead or target.dead then return end
    local use = room:useVirtualCard("slash", nil, target, to, MAIN, true)
    if use then
      if use.damageDealt then
        if not target.dead then
          room:setPlayerMark(target, "@@tj379__saying-turn", 1)
        end
      else
        for _ = 1, 2 do
          if player.dead or target.dead then return end
          room:useVirtualCard("slash", nil, target, player, MAIN, true)
        end
      end
    end
  end,
})

-- AI（其他角色的回合）：只在孙鸢是友方时用——弃一张最不值钱的非基本牌，令她对手牌 ≤ 1 的敌人视为使用【杀】
-- （没造成伤害时她会对我连出两张【杀】，所以挑不太可能有【闪】的目标）。
saying_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local owner = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if not owner then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local card = Fk:cloneCard("slash")
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room.alive_players) do
      if p ~= owner and ai:isEnemy(p) and p:getHandcardNum() <= 1 and
        owner:canUseTo(card, p, { bypass_distances = false, bypass_times = true }) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = owner, tos = { p }, card = card }
        end) - ai:getCardValue(id, "keep_value") / 10
        if v > best_val then best, best_val = { { id }, { owner, p } }, v end
      end
    end
    return best, best_val
  end,
})

return saying_active
