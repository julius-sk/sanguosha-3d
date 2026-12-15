-- General: 董绾 (tj345__dongwan) / Skill: 介绫 (tj345__jieling)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jieling.lua (FreeKill community package, GPL-3.0)
local tj345__jieling = fk.CreateSkill {
  name = "tj345__jieling",
}

Fk:loadTranslationTable{
  ["tj345__jieling"] = "介绫",
  [":tj345__jieling"] = "出牌阶段每种花色组合限一次，你可以将两张花色不同的手牌当无距离与次数限制的【杀】使用。若此【杀】对目标角色造成过伤害，则其失去1点体力，否则其获得1个“生妒”标记。",

  ["#tj345__jieling"] = "介绫：将两张花色不同的手牌当【杀】使用，若造成伤害其失去1点体力，若未造成伤害其获得“生妒”标记",

}

-- unordered pair of suits -> unique id
local function getCombinationID(a, b)
  if a > b then
    a, b = b, a
  end
  return a * 10 + b
end

tj345__jieling:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj345__jieling",
  pattern = "slash",
  handly_pile = true,
  card_filter = function (self, player, to_select, selected)
    if #selected >= 2 or not table.contains(player:getHandlyIds(), to_select) then return false end
    local suit = Fk:getCardById(to_select).suit
    if suit == Card.NoSuit then return false end
    if #selected == 1 then
      local suit2 = Fk:getCardById(selected[1]).suit
      return suit ~= suit2 and
        not table.contains(player:getTableMark("tj345__jieling-phase"), getCombinationID(suit, suit2))
    end
    return true
  end,
  view_as = function (self, player, cards)
    if #cards ~= 2 then return end
    local card = Fk:cloneCard("slash")
    card:addSubcards(cards)
    card.skillName = tj345__jieling.name
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
    local room = player.room
    room:addTableMark(player, "tj345__jieling-phase",
      getCombinationID(Fk:getCardById(use.card.subcards[1]).suit, Fk:getCardById(use.card.subcards[2]).suit))
  end,
  after_use = function (self, player, use)
    local room = player.room
    for _, p in ipairs(use.tos) do
      if not p.dead then
        if use.damageDealt and use.damageDealt[p] then
          room:loseHp(p, 1, tj345__jieling.name)
        elseif table.find(room.alive_players, function (q)
          return q:hasSkill("tj345__shengdu", true)
        end) then
          room:addPlayerMark(p, "@tj345__shengdu", 1)
        end
      end
    end
  end,
  enabled_at_response = Util.FalseFunc,
})

tj345__jieling:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return card and table.contains(card.skillNames, tj345__jieling.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, tj345__jieling.name)
  end,
})

-- AI: two cheap hand cards of different suits (no peach) as an unlimited 【杀】 on the best enemy;
--     the second card is paid for, a hit also costs the target 1 hp
tj345__jieling:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    cards = table.slice(cards, 1, 5)
    local best, best_val = nil, 0
    for i = 1, #cards - 1 do
      ai:selectCard(cards[i], true)
      for j = i + 1, #cards do
        if table.contains(ai:getEnabledCards(), cards[j]) then
          ai:selectCard(cards[j], true)
          local card = ai:getSelectedCard()
          if card then
            for _, p in ipairs(ai:getEnabledTargets()) do
              if ai:isEnemy(p) then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = ai.player, tos = { p }, card = card }
                end) - 40
                if v > best_val then best, best_val = { { cards[i], cards[j] }, { p } }, v end
              end
            end
          end
          ai:unSelectAllTargets()
          ai:selectCard(cards[j], false)
        end
      end
      ai:selectCard(cards[i], false)
    end
    return best, best_val
  end,
})

return tj345__jieling
