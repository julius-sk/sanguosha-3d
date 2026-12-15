-- General: tj072__caoxian (曹宪)  Skill: tj072__lingxi (灵犀)
-- adapted from tenyear/pkg/tenyear_huicui/skills/lingxi.lua (GPL-3.0)
local tj072__lingxi = fk.CreateSkill {
  name = "tj072__lingxi",
  derived_piles = "tj072__lingxi_wing",
}

Fk:loadTranslationTable{
  ["tj072__lingxi"] = "灵犀",
  [":tj072__lingxi"] = "出牌阶段开始时或结束时，你可以将至多体力上限张牌置于武将牌上，称为“翼”。“翼”被移去后，你将手牌调整至“翼”花色数的两倍张。",

  ["tj072__lingxi_wing"] = "翼",
  ["#tj072__lingxi-ask"] = "灵犀：你可以将至多 %arg 张牌置为“翼”",

}

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj072__lingxi.name) and player.phase == Player.Play and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = player.maxHp,
      include_equip = true,
      skill_name = tj072__lingxi.name,
      cancelable = true,
      prompt = "#tj072__lingxi-ask:::"..player.maxHp,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("tj072__lingxi_wing", event:getCostData(self).cards, true, tj072__lingxi.name)
  end,
}

tj072__lingxi:addEffect(fk.EventPhaseStart, spec)
tj072__lingxi:addEffect(fk.EventPhaseEnd, spec)

tj072__lingxi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj072__lingxi.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromSpecialName == "tj072__lingxi_wing" then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = {}
    for _, id in ipairs(player:getPile("tj072__lingxi_wing")) do
      local suit = Fk:getCardById(id).suit
      table.insertIfNeed(suits, suit)
    end
    table.removeOne(suits, Card.NoSuit)
    local x = (2 * #suits) - player:getHandcardNum()
    if x > 0 then
      player:drawCards(x, tj072__lingxi.name)
    elseif x < 0 then
      room:askToDiscard(player, {
        min_num = -x,
        max_num = -x,
        include_equip = false,
        skill_name = tj072__lingxi.name,
        cancelable = false,
      })
    end
  end,
})

-- AI：把手牌里不值钱的牌置为“翼”，优先凑新花色（翼的花色数决定移去后补到几张），手里至少留两张；不放装备。
tj072__lingxi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local player = ai.player
    local hand = table.filter(ai:getEnabledCards(), function(id) return table.contains(player:getCardIds("h"), id) end)
    ai:sortCards(hand, "keep_value")
    local suits = {}
    for _, id in ipairs(player:getPile("tj072__lingxi_wing")) do suits[Fk:getCardById(id).suit] = true end
    local room_n = math.min(player.maxHp, #hand - 2)
    local pick = {}
    for _, id in ipairs(hand) do
      local s = Fk:getCardById(id).suit
      if #pick < room_n and not suits[s] then
        suits[s] = true
        table.insert(pick, id)
      end
    end
    return pick, #pick
  end,
})

return tj072__lingxi
