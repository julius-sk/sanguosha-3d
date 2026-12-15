-- 伍孚 (tj359__wufu) / 绝忾 (tj359__juekai)
-- adapted from tenyear/pkg/tenyear_yj/skills/juekai.lua (FreeKill community package, GPL-3.0)

local tj359__juekai = fk.CreateSkill {
  name = "tj359__juekai",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj359__juekai"] = "绝忾",
  [":tj359__juekai"] = "限定技，出牌阶段，你可以视为未发动过“忠锷”，然后本阶段获得过牌的角色不能再使用手牌直到本阶段结束，你本回合可以将装备区的牌当作任意基本牌使用。",

  ["#tj359__juekai"] = "绝忾：视为未发动过“忠锷”，本阶段获得过牌的角色不能再使用手牌，你本回合可以将装备区的牌当任意基本牌使用",
  ["tj359__juekai_target"] = "获得过牌",
  ["@@tj359__juekai_prohibit-phase"] = "绝忾",

}

tj359__juekai:addEffect("active", {
  anim_type = "control",
  prompt = "#tj359__juekai",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if to_select:getMark("tj359__juekai-phase") > 0 then
      return { {content = "tj359__juekai_target", type = "normal"} }
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj359__juekai.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if player:hasSkill("tj359__zhonge", true) then
      player:clearSkillHistory("tj359__zhonge")
    end
    room:setBanner("tj359__juekai-phase", true)
    -- this turn: equip-area cards may be used as any basic card
    if not player:hasSkill("tj359__juekai_viewas&", true) then
      room:handleAddLoseSkills(player, "tj359__juekai_viewas&", nil, false, true)
      local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn_event then
        turn_event:addCleaner(function()
          room:handleAddLoseSkills(player, "-tj359__juekai_viewas&", nil, false, true)
        end)
      end
    end
  end,
})

tj359__juekai:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("tj359__juekai-phase") == 0 or Fk:currentRoom():getBanner("tj359__juekai-phase") == nil then return false end
    local subcards = card:isVirtual() and card.subcards or { card.id }
    return #subcards > 0 and
      table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
  end,
})

tj359__juekai:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("tj359__juekai-phase") ~= 0 or player.dead then return false end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and #move.moveInfo > 0 then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj359__juekai-phase", 1)
  end,
})

tj359__juekai:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.MoveCards, 999, function(e)
      for _, move in ipairs(e.data) do
        if move.to and not move.to.dead and move.toArea == Card.PlayerHand and #move.moveInfo > 0 then
          room:setPlayerMark(move.to, "tj359__juekai-phase", 1)
        end
      end
    end, Player.HistoryPhase)
  end
end)

-- AI: only after 忠锷 was used this phase (to reset it), and last in the phase because it also locks
-- the hand of everyone who gained cards this phase (usually including wufu himself)
tj359__juekai:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.1,
  think = function(self, ai)
    local player = ai.player
    if not player:hasSkill("tj359__zhonge") or player:usedSkillTimes("tj359__zhonge", Player.HistoryPhase) == 0 then
      return
    end
    return { {}, {} }, 50
  end,
})

return tj359__juekai
