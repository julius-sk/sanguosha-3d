local rouke = fk.CreateSkill {
  name = "ofl__rouke",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__rouke"] = "柔克",
  [":ofl__rouke"] = "锁定技，当你在摸牌阶段外获得不少于两张牌后，你摸一张牌。",
}

rouke:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(rouke.name) and player.phase ~= Player.Draw then
      local n = 0
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          n = n + #move.moveInfo
          if n > 1 then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, rouke.name)
  end,
})

return rouke
