
local quanchong = fk.CreateSkill{
  name = "ofl_shi__quanchong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__quanchong"] = "权宠",
  [":ofl_shi__quanchong"] = "锁定技，在你的回合外，若你没有手牌，你于此回合结束后执行一个额外回合。",
}

quanchong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(quanchong.name) and
      player:isKongcheng() and player.room:getCurrent() and player.room:getCurrent() ~= player and
      player:usedSkillTimes(quanchong.name, Player.HistoryTurn) == 0 then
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
    player:gainAnExtraTurn(true, quanchong.name)
  end,
})

return quanchong
