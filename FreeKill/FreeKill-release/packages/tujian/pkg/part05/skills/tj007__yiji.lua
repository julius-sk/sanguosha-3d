-- General: tj007__mouguojia (谋郭嘉)  Skill: 遗计
-- adapted from standard_ex/pkg/general/skills/yiji.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：摸X+1张（X为已损失的体力值）；可分配的是「牌」（含装备区）。

local yiji = fk.CreateSkill{
  name = "tj007__yiji",
}

Fk:loadTranslationTable{
  ["tj007__yiji"] = "遗计",
  [":tj007__yiji"] = "当你受到1点伤害后，你可以摸X+1张牌（X为你已损失的体力值），然后你可以将至多两张牌交给其他角色。",

  ["#tj007__yiji-give"] = "遗计：你可以将至多两张牌交给其他角色",
}

yiji:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(player:getLostHp() + 1, yiji.name)
    if player.dead or player:isNude() or #room:getOtherPlayers(player, false) == 0 then return end
    room:askToYiji(player, {
      cards = player:getCardIds("he"),
      targets = room:getOtherPlayers(player, false),
      skill_name = yiji.name,
      min_num = 0,
      max_num = 2,
      prompt = "#tj007__yiji-give",
    })
  end,
})

-- AI：总发动摸牌；手牌≥3 时把最不值钱的至多两张手牌交给手牌最少的友方，没有友方就不给。
yiji:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

local function yijiTarget(ai)
  local best
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
  end
  return best
end

yiji:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    if ai.player:getHandcardNum() < 3 or not yijiTarget(ai) then return nil, 0 end
    local hand = ai.player:getCardIds("h")
    local cards = table.filter(ai:getEnabledCards(), function(id) return table.contains(hand, id) end)
    if #cards == 0 then return nil, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, math.min(2, #cards) + 1), 1
  end,
  choose_players = function(self, ai)
    local to = yijiTarget(ai)
    if not to then return nil, 0 end
    return { to }, 1
  end,
})

return yiji
