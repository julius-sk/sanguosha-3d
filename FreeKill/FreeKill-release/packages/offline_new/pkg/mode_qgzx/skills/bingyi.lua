
local bingyi = fk.CreateSkill{
  name = "ofl_qg__bingyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__bingyi"] = "病疑",
  [":ofl_qg__bingyi"] = "锁定技，每回合限一次，当你失去最后的手牌时，你摸六张牌。",
}

bingyi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(bingyi.name) and player:isKongcheng() and
      player:usedSkillTimes(bingyi.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player then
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
    player:drawCards(6, bingyi.name)
  end,
})

return bingyi
