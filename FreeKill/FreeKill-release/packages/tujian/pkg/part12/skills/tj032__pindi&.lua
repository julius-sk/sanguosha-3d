-- General: 谋陈群 (tj032__mouchenqun) / 品第分发给其他角色的部分 (tj032__pindi&)
-- original
-- 判断（待用户确认）：「令品阶-2X」是交牌者自己的品阶；交牌者没有品阶时也可以交，但品阶不变。
local P = require "packages.tujian.pkg.part12.pinjie_util"

local MAIN = "tj032__pindi"

local pindi_give = fk.CreateSkill {
  name = "tj032__pindi&",
}

Fk:loadTranslationTable{
  ["tj032__pindi&"] = "品第",
  [":tj032__pindi&"] = "出牌阶段限一次，你可以交给谋陈群X张手牌，然后你的品阶数-2X（品阶提高）。",

  ["#tj032__pindi&"] = "品第：交给谋陈群X张手牌，然后你的品阶数-2X（品阶提高）",
}

pindi_give:addEffect("active", {
  mute = true,
  prompt = "#tj032__pindi&",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and not player:isKongcheng() and
      table.find(Fk:currentRoom().alive_players, function(p) return p ~= player and p:hasSkill(MAIN) end)
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill(MAIN)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    room:notifySkillInvoked(to, MAIN, "support")
    local x = #effect.cards
    room:moveCardTo(effect.cards, Card.PlayerHand, to, fk.ReasonGive, MAIN, nil, false, player)
    if not player.dead then
      P.change(player, -2 * x)
    end
  end,
})

-- AI：陈群的友方手牌多于体力且品阶 ≥4 时，交给陈群一张最不值钱的手牌（降低自己的品阶受创律保护）
local U12 = require "packages.tujian.pkg.part12.p12_util"
pindi_give:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if not P.has(player) or P.get(player) < 4 or player:getHandcardNum() <= player.hp then return end
    local to = table.find(player.room.alive_players, function(p)
      return p ~= player and p:hasSkill(MAIN) and ai:isFriend(p)
    end)
    if not to then return end
    local cards = table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return end
    return { U12.aiCheapest(ai, cards, 1), { to } }, 10
  end,
})

return pindi_give
