-- 樊玉凤 (tj334__fanyufeng) / 醮影 (tj334__jiaoying)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jiaoying.lua (FreeKill community package, GPL-3.0)

local tj334__jiaoying = fk.CreateSkill {
  name = "tj334__jiaoying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj334__jiaoying"] = "醮影",
  [":tj334__jiaoying"] = "锁定技，当其他角色获得你的手牌后，其本回合不能使用或打出与获得的牌颜色相同的牌，然后此回合结束时，若其本回合没有再使用牌，你令一名角色摸五张牌。",

  ["@@tj334__jiaoying-turn"] = "醮影",
  ["#tj334__jiaoying-choose"] = "醮影：令一名角色摸五张牌",

}

tj334__jiaoying:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj334__jiaoying.name) then
      for _, move in ipairs(data) do
        if move.from == player and move.to and move.to ~= player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = player:getTableMark("tj334__jiaoying_targets-turn")
    for _, move in ipairs(data) do
      if move.from == player and move.to and move.to ~= player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            local color = Fk:getCardById(info.cardId).color
            if color ~= Card.NoColor then
              room:addTableMarkIfNeed(move.to, "tj334__jiaoying_colors-turn", color)
              table.insertIfNeed(targets, move.to)
              room:setPlayerMark(move.to, "@@tj334__jiaoying-turn", 1)
            end
          end
        end
      end
    end
    room:setPlayerMark(player, "tj334__jiaoying_targets-turn", targets)
  end,
})

tj334__jiaoying:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return table.contains(player:getTableMark("tj334__jiaoying_targets-turn"), target)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:removeTableMark(player, "tj334__jiaoying_targets-turn", target)
  end,
})

-- at the end of that turn: for each such character who used no further card, one character draws five
tj334__jiaoying:addEffect(fk.TurnEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and #player:getTableMark("tj334__jiaoying_targets-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #player:getTableMark("tj334__jiaoying_targets-turn")
    room:setPlayerMark(player, "tj334__jiaoying_targets-turn", 0)
    for _ = 1, n do
      if player.dead then return end
      local tos = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj334__jiaoying-choose",
        skill_name = tj334__jiaoying.name,
        cancelable = false,
      })
      if #tos > 0 then
        tos[1]:drawCards(5, tj334__jiaoying.name)
      end
    end
  end,
})

tj334__jiaoying:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("tj334__jiaoying_colors-turn"), card.color)
  end,
  prohibit_response = function(self, player, card)
    return card and table.contains(player:getTableMark("tj334__jiaoying_colors-turn"), card.color)
  end,
})

-- AI (forced choice; default would be random): draw five goes to the friend (or self) with the fewest hand cards
tj334__jiaoying:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})

return tj334__jiaoying
