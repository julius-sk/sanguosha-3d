-- General: tj196__luxun (陆逊)  Skill: 探龙
-- adapted from offline_new/pkg/shzj/skills/tanlong.lua (FreeKill community package, GPL-3.0)

local tj196__tanlong = fk.CreateSkill({
  name = "tj196__tanlong",
})

Fk:loadTranslationTable{
  ["tj196__tanlong"] = "探龙",
  [":tj196__tanlong"] = "出牌阶段限X+1次（X为处于连环状态的角色数且至多为4），你可以与一名角色拼点，赢的角色获得另一名角色的拼点牌，然后其视为对自己使用一张【铁索连环】。",

  ["#tj196__tanlong"] = "探龙：与一名角色拼点，赢者获得对方的拼点牌并视为对自己使用【铁索连环】",
}

tj196__tanlong:addEffect("active", {
  anim_type = "control",
  prompt = "#tj196__tanlong",
  card_num = 0,
  target_num = 1,
  times = function(self, player)
    return player.phase == Player.Play and
    math.min(4, #table.filter(Fk:currentRoom().alive_players, function (p)
      return p.chained
    end)) + 1 - player:usedSkillTimes(tj196__tanlong.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj196__tanlong.name, Player.HistoryPhase) <=
      math.min(4, #table.filter(Fk:currentRoom().alive_players, function (p)
        return p.chained
      end))
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({target}, tj196__tanlong.name)
    local winner, card = nil, nil
    if pindian.results[target].winner == player then
      winner = player
      card = pindian.results[target].toCard
    elseif pindian.results[target].winner == target then
      winner = target
      card = pindian.fromCard
    end
    if winner and not winner.dead then
      -- 牌面：赢的角色获得（不是「可以获得」）另一名角色的拼点牌
      if card and room:getCardArea(card) == Card.DiscardPile then
        room:moveCardTo(card, Card.PlayerHand, winner, fk.ReasonJustMove, tj196__tanlong.name, nil, true, winner)
      end
      if not winner.dead then
        room:useVirtualCard("iron_chain", nil, winner, winner, tj196__tanlong.name)
      end
    end
  end,
})

-- 手里有点数 >= 10 的牌、且还有别的牌时，与手牌最少的敌人拼点
tj196__tanlong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local hand = ai.player:getCardIds("h")
    if #hand < 2 or not table.find(hand, function(id) return Fk:getCardById(id).number >= 10 end) then return nil end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil end
    return { {}, { best } }, 40
  end,
})

return tj196__tanlong
