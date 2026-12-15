-- General: 谋荀彧 (tj015__mouxunyu) / Skill: 弼佐 (tj015__bizuo)
-- adapted from tenyear/pkg/tenyear_mou/skills/bizuo.lua (FreeKill community package, GPL-3.0)
local tj015__bizuo = fk.CreateSkill{
  name = "tj015__bizuo",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj015__bizuo"] = "弼佐",
  [":tj015__bizuo"] = "限定技，每回合结束时，若1号位或同势力一名角色体力值为全场最小，你可以令一名角色执行一个额外回合。此回合内，除其外的其他角色非锁定技失效；此回合结束时，你获得此回合所有不因弃置而进入弃牌堆的牌，然后可以将其中任意张牌交给任意名其他角色。",

  ["#tj015__bizuo-choose"] = "弼佐：令一名角色执行一个额外回合！",
  ["@@tj015__bizuo-turn"] = "弼佐",
  ["#tj015__bizuo-give"] = "弼佐：你可以分配本回合所有不因弃置进入弃牌堆的牌",

}

tj015__bizuo:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj015__bizuo.name) and
      player:usedSkillTimes(tj015__bizuo.name, Player.HistoryGame) == 0 and
      table.find(player.room.alive_players, function (to)
        -- seat 1, or a player of the same kingdom as you (yourself included)
        return (to.seat == 1 or to.kingdom == player.kingdom) and
          table.every(player.room.alive_players, function (p)
            return p.hp >= to.hp
          end)
      end) ~= nil
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj015__bizuo-choose",
      skill_name = tj015__bizuo.name,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(to, tj015__bizuo.name, player.id)
    to:gainAnExtraTurn(true, tj015__bizuo.name)
  end,
})

tj015__bizuo:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.reason == tj015__bizuo.name
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local src = player:getMark(tj015__bizuo.name)[1]
    room:setPlayerMark(player, "@@tj015__bizuo-turn", src)
    room:removeTableMark(player, tj015__bizuo.name, src)
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p.id ~= src then
        room:addPlayerMark(p, MarkEnum.UncompulsoryInvalidity.."-turn", 1)
      end
    end
  end,
})

tj015__bizuo:addEffect(fk.TurnEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if target:getMark("@@tj015__bizuo-turn") == player.id and not player.dead then
      local cards = {}
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end, Player.HistoryTurn)
      cards = table.filter(cards, function (id)
        return table.contains(player.room.discard_pile, id)
      end)
      if #cards > 0 then
        event:setCostData(self, {cards = cards})
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards ---@type integer[]
    room:obtainCard(player, cards, false, fk.ReasonJustMove, player, tj015__bizuo.name)
    if player.dead then return end
    cards = table.filter(player:getCardIds("h"), function(id)
      return table.contains(cards, id)
    end)
    if #cards == 0 then return end
    room:askToYiji(player, {
      min_num = 0,
      max_num = #cards,
      skill_name = tj015__bizuo.name,
      targets = room:getOtherPlayers(player),
      cards = cards,
      prompt = "#tj015__bizuo-give",
    })
  end,
})

-- AI: (limited) take the extra turn yourself; the cards gained are kept (no 分配 AI).
tj015__bizuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if table.contains(ai:getEnabledTargets(), ai.player) then return { ai.player }, 1 end
    return {}, 0
  end,
})

return tj015__bizuo
