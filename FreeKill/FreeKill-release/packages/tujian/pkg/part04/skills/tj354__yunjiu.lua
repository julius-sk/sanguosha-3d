-- General: 袁胤 (tj354__yuanyin)
-- Skill: 运柩 (tj354__yunjiu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yunjiu.lua

local yunjiu = fk.CreateSkill{
  name = "tj354__yunjiu",
}

Fk:loadTranslationTable{
  ["tj354__yunjiu"] = "运柩",
  [":tj354__yunjiu"] = "当一名角色因死亡而弃置的牌进入弃牌堆前，你可以将其中一张牌交给一名其他角色，然后你加1点体力上限并回复1点体力。",

  ["#tj354__yunjiu-give"] = "运柩：你可以将 %dest 的一张牌交给一名其他角色，然后你加1点体力上限并回复1点体力",
}

-- fk.Death fires before the victim's cards are thrown (fk.BuryVictim), so the cards are still in the areas.
yunjiu:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yunjiu.name) and not target:isAllNude() and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = target:getCardIds("hej")
    local toGive = room:askToYiji(player, {
      cards = cards,
      targets = room:getOtherPlayers(player, false),
      skill_name = yunjiu.name,
      min_num = 0,
      max_num = 1,
      prompt = "#tj354__yunjiu-give::"..target.id,
      expand_pile = cards,
      cancelable = true,
      skip = true,
    })
    for pid, cids in pairs(toGive) do
      if #cids > 0 then
        event:setCostData(self, { tos = { room:getPlayerById(pid) }, cards = cids })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    if not to.dead then
      room:moveCardTo(dat.cards, Card.PlayerHand, to, fk.ReasonGive, yunjiu.name, nil, false, player)
    end
    if player.dead then return end
    room:changeMaxHp(player, 1)
    if player:isWounded() and not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = yunjiu.name,
      }
    end
  end,
})

-- AI：总是发动（加上限并回血）。有队友就把最值钱的一张交给最需要的队友；没有队友时把最不值钱的交给敌人。
local function yunjiuPlan(ai)
  if ai.mem.yunjiu ~= nil then return ai.mem.yunjiu end
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local plan = false
  if #cards > 0 then
    if to then
      plan = { to, cards[#cards] }
    else
      local targets = ai:getEnabledTargets()
      if #targets > 0 then plan = { targets[1], cards[1] } end
    end
  end
  ai.mem.yunjiu = plan
  return plan
end
yunjiu:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    local plan = yunjiuPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = yunjiuPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return yunjiu
