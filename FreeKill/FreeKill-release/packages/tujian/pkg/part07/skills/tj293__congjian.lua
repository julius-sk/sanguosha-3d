-- General: 张绣 (tj293__zhangxiu) / Skill: 从谏 (tj293__congjian)
-- adapted from shzl/pkg/thunder/skills/congjian.lua (FreeKill community package, GPL-3.0)
local tj293__congjian = fk.CreateSkill {
  name = "tj293__congjian",
}

Fk:loadTranslationTable{
  ["tj293__congjian"] = "从谏",
  [":tj293__congjian"] = "当你成为锦囊牌的目标后，若此牌目标数大于1，你可以交给一名其他目标角色一张牌，若此牌为装备牌，你摸两张牌，否则你摸一张牌。",

  ["#tj293__congjian-give"] = "从谏：你可以将一张牌交给另一名目标角色并摸一张牌，若交出装备牌，改为摸两张",

}

tj293__congjian:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj293__congjian.name) and data.card.type == Card.TypeTrick and not player:isNude() and
      table.find(data.use.tos, function(p)
        return p ~= player and not p.dead
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = table.filter(data.use.tos, function(p) return p ~= player end),
      skill_name = tj293__congjian.name,
      prompt = "#tj293__congjian-give",
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, {tos = tos, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = Fk:getCardById(event:getCostData(self).cards[1]).type == Card.TypeEquip and 2 or 1
    room:obtainCard(event:getCostData(self).tos[1], event:getCostData(self).cards, true, fk.ReasonGive, player, tj293__congjian.name)
    if not player.dead then
      player:drawCards(x, tj293__congjian.name)
    end
  end,
})

-- 只交给友方：装备牌（手里的优先，摸两张）> 最不值钱的手牌（摸一张，等于换牌）
local function congjianPlan(ai)
  if ai.mem.tj293__congjian ~= nil then return ai.mem.tj293__congjian end
  local plan = false
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  if to then
    local hand = ai.player:getCardIds("h")
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local id = table.find(cards, function(c) return Fk:getCardById(c).type == Card.TypeEquip and table.contains(hand, c) end) or
      table.find(cards, function(c) return table.contains(hand, c) end)
    if id then plan = { to, { id } } end
  end
  ai.mem.tj293__congjian = plan
  return plan
end
tj293__congjian:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = congjianPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = congjianPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj293__congjian
