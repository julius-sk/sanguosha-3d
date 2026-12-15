local aoyan = fk.CreateSkill{
  name = "mini__aoyan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__aoyan"] = "㜜妍",
  [":mini__aoyan"] = "锁定技，一名角色的结束阶段，若你本回合失去过牌，你摸一张牌。",

  ["$mini__aoyan1"] = "祈月拜天，只求父亲功成。",
  ["$mini__aoyan2"] = "天不弃大汉，小女愿舍身除贼。",
}

aoyan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(aoyan.name) and target.phase == Player.Finish and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, aoyan.name)
  end,
})

return aoyan
