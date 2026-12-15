-- General: tj028__mouwangyi (谋王异)  Skill: 秘计
-- 改编自 OL 界王异〖秘计〗(packages/ol/pkg/ol_exyj/skills/miji.lua, GPL-3.0)
-- 与官方的区别：只能交给一名其他角色；交出的牌被其使用时不能被响应。

local miji = fk.CreateSkill {
  name = "tj028__miji",
}

Fk:loadTranslationTable{
  ["tj028__miji"] = "秘计",
  [":tj028__miji"] = "结束阶段，你可以摸X张牌（X为你已损失的体力值），然后可以将至多等量的牌交给一名其他角色，这些交给的牌被其使用时无法被响应。",

  ["#tj028__miji-invoke"] = "秘计：是否摸 %arg 张牌？",
  ["#tj028__miji-give"] = "秘计：你可以将至多 %arg 张牌交给一名其他角色，这些牌被其使用时不能被响应",
  ["@@tj028__miji-inhand"] = "秘计",
}

miji:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(miji.name) and target.phase == Player.Finish and player:isWounded() and
      (target == player or player:getMark("@@tj028__zhenlie-turn") > 0)
  end,
  -- 自己的回合里又选过〖贞烈〗第2项：本阶段可以发动两次
  trigger_times = function(self, event, target, player, data)
    return (target == player and player:getMark("@@tj028__zhenlie-turn") > 0) and 2 or 1
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = miji.name,
      prompt = "#tj028__miji-invoke:::" .. player:getLostHp(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getLostHp()
    player:drawCards(n, miji.name)
    local others = room:getOtherPlayers(player, false)
    if player.dead or player:isNude() or #others == 0 or n == 0 then return end
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = n,
      min_num = 1,
      max_num = 1,
      targets = others,
      skill_name = miji.name,
      prompt = "#tj028__miji-give:::" .. n,
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, tos[1], fk.ReasonGive, miji.name, nil, false, player, "@@tj028__miji-inhand")
    end
  end,
})

miji:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    if target ~= player then return false end
    local ids = Card:getIdList(data.card)
    return #ids > 0 and table.every(ids, function(id)
      return Fk:getCardById(id, true):getMark("@@tj028__miji-inhand") > 0
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

-- AI：摸牌总是发动。给牌：只给队友（手牌最少的），优先给【杀】和锦囊（其使用时不能被响应），
-- 自己至少留 2 张手牌；没有合适的牌就不给。
local function mijiPlan(ai)
  if ai.mem.miji ~= nil then return ai.mem.miji end
  local plan = false
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  local max = ai.data[4].max_c_num or 1
  local spare = ai.player:getHandcardNum() - 2
  if to and spare > 0 then
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return table.contains(ai.player:getCardIds("h"), id) and (c.trueName == "slash" or c.type == Card.TypeTrick)
    end)
    cards = table.slice(cards, 1, math.min(max, spare, #cards) + 1)
    if #cards > 0 then plan = { to, cards } end
  end
  ai.mem.miji = plan
  return plan
end

miji:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

miji:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = mijiPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = mijiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return miji
