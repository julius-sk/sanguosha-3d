local hongqi = fk.CreateSkill {
  name = "hongqi",
  tags = { Skill.Lord, Skill.Limited },
}

Fk:loadTranslationTable{
  ["hongqi"] = "洪起",
  [":hongqi"] = "主公技，限定技，准备阶段，你可以视为使用一张【万箭齐发】，然后所有其他魏势力角色依次可以使用一张【杀】。",

  ["#hongqi-slash"] = "洪起：你可以使用一张【杀】",
}

hongqi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.phase == Player.Start and
      player:hasSkill(hongqi.name) and
      player:usedSkillTimes(hongqi.name, Player.HistoryGame) == 0 and
      player:canUse(Fk:cloneCard("archery_attack"))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:useCard{
      from = player,
      tos = nil,
      card = Fk:cloneCard("archery_attack"),
    }

    local weiGenerals = table.filter(room:getOtherPlayers(player), function(p)
      return p.kingdom == "wei"
    end)

    table.forEach(weiGenerals, function(p)
      if p:isAlive() then
        local use = room:askToUseCard(
          p,
          {
            pattern = "slash",
            skill_name = hongqi.name,
            prompt = "#hongqi-slash",
          }
        )

        if use then
          room:useCard(use)
        end
      end
    end)
  end,
})

return hongqi
