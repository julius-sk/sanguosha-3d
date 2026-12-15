
local caishis = fk.CreateSkill {
  name = "caishis",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["caishis"] = "裁势",
  [":caishis"] = "<a href='ctzy__confront'>对弈技</a>，结束阶段，若你本回合弃置的牌数大于你的当前体力值，你可以令对手弃置一张手牌。",

  ["ctzy__confront"] = "#\"<b>对弈技</b>\"：一种技能标签，仅场上剩两名角色时可发动的技能。",

  ["#caishis-invoke"] = "裁势：你可以令 %dest 弃置一张手牌",
}

caishis:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(caishis.name) and player.phase == Player.Finish and
      #player.room:getAlivePlayers(false) == 2 and not player:getNextAlive():isNude() then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                n = n + 1
                if n >= player.hp then
                  return true
                end
              end
            end
          end
        end
      end, Player.HistoryTurn)
      return n >= player.hp
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = caishis.name,
      prompt = "#caishis-invoke::"..player:getNextAlive().id,
    }) then
      event:setCostData(self, { tos = { player:getNextAlive() } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player:getNextAlive(), {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = caishis.name,
      cancelable = false,
    })
  end,
})

return caishis
