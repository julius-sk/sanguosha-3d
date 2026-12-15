-- General: 潘濬 (tj236__panjun) / Skill: 观微 (tj236__guanwei)
-- adapted from tenyear/pkg/tenyear_xinghuo/skills/guanwei.lua (FreeKill community package, GPL-3.0)
local tj236__guanwei = fk.CreateSkill {
  name = "tj236__guanwei",
}

Fk:loadTranslationTable{
  ["tj236__guanwei"] = "观微",
  [":tj236__guanwei"] = "每回合限一次，一名角色的出牌阶段结束时，若其本回合使用过重复花色的牌，你可以重铸任意张牌，令其摸两张牌并执行一个额外的出牌阶段。",

  ["#tj236__guanwei-invoke"] = "观微：你可以重铸任意张牌，令 %dest 摸两张牌并执行一个额外出牌阶段",
}

tj236__guanwei:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj236__guanwei.name) and target.phase == Player.Play and
      player:usedSkillTimes(tj236__guanwei.name, Player.HistoryTurn) == 0 and not player:isNude() and not target.dead then
      -- the target must have used two cards sharing a suit this turn
      local suits = {}
      return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        if use.from == target and use.card.suit ~= Card.NoSuit then
          if suits[use.card.suit] then
            return true
          end
          suits[use.card.suit] = true
        end
      end, Player.HistoryTurn) > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = tj236__guanwei.name,
      cancelable = true,
      prompt = "#tj236__guanwei-invoke::"..target.id,
    })
    if #cards > 0 then
      event:setCostData(self, {tos = {target}, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:recastCard(event:getCostData(self).cards, player, tj236__guanwei.name)
    if not target.dead then
      target:drawCards(2, tj236__guanwei.name)
      if not target.dead then
        target:gainAnExtraPhase(Player.Play, tj236__guanwei.name)
      end
    end
  end,
})

-- AI: only for friends (incl. myself): recast my least valuable card, friend draws 2 + extra play phase
tj236__guanwei:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj236__guanwei
