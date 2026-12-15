-- General: 界吕蒙 (tj187__jielvmeng) / Skill: 涉猎 (tj187__shelie)
-- adapted from shzl/pkg/god/skills/shelie.lua (FreeKill community package, GPL-3.0)
local tj187__shelie = fk.CreateSkill {
  name = "tj187__shelie",
}

Fk:loadTranslationTable{
  ["tj187__shelie"] = "涉猎",
  [":tj187__shelie"] = "摸牌阶段，你可以改为亮出牌堆顶的五张牌，然后获得其中每种花色的牌各一张并将剩余牌蓄谋。",

  ["#tj187__shelie-choose"] = "涉猎：获得不同花色的牌各一张",

}

local U = require "packages.utility.utility"

Fk:addPoxiMethod{
  name = "tj187__shelie",
  card_filter = function(to_select, selected, data)
    ---@cast data integer[][]
    if table.contains(data[2], to_select) then return true end
    local suit = Fk:getCardById(to_select).suit
    return table.every(data[2], function (id)
      return Fk:getCardById(id).suit ~= suit
    end)
  end,
  feasible = Util.TrueFunc,
}

tj187__shelie:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj187__shelie.name) and player.phase == Player.Draw and not data.phase_end
  end,
  on_use = function(self, event, target, player, data)
    data.phase_end = true
    local room = player.room
    local cards = room:getNCards(5)
    room:turnOverCardsFromDrawPile(player, cards, tj187__shelie.name)
    local get = {}
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      if table.every(get, function (id2)
        return Fk:getCardById(id2).suit ~= suit
      end) then
        table.insert(get, id)
      end
    end
    get = room:askToArrangeCards(player, {
      skill_name = tj187__shelie.name,
      card_map = cards,
      prompt = "#tj187__shelie-choose",
      free_arrange = false,
      box_size = 0,
      max_limit = {5, 4},
      min_limit = {0, #get},
      poxi_type = "tj187__shelie",
      default_choice = {{}, get},
    })[2]
    if #get > 0 then
      room:obtainCard(player, get, true, fk.ReasonPrey, player, tj187__shelie.name)
    end
    -- the remaining cards are premeditated (蓄谋) into your judge area
    for _, id in ipairs(cards) do
      if player.dead or player:isJudgeAreaSealed() then break end
      if not table.contains(get, id) and room:getCardArea(id) == Card.Processing then
        U.premeditate(player, id, tj187__shelie.name, player)
      end
    end
    room:cleanProcessingArea(cards)
  end,
})

-- AI: 3~4 cards + premeditated rest beats a normal 2-card draw; the pick defaults to one card per suit
tj187__shelie:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj187__shelie
