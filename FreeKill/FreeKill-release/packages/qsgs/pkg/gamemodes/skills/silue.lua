local silue = fk.CreateSkill {
  name = "impasse_silue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["impasse_silue"] = "思略",
  [":impasse_silue"] = "锁定技，摸牌阶段，你改为摸等同于体力值张牌。暴走：改为获得其他角色各一张牌。",
}

silue:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(silue.name) and player.phase == Player.Draw and not data.phase_end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    if player:getMark("impasse_frantic") > 0 then
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if player.dead then break end
        if not p.dead and not p:isNude() then
          local c = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = silue.name,
          })
          room:obtainCard(player, c, false, fk.ReasonPrey, player, silue.name)
        end
      end
    else
      player:drawCards(player.hp, silue.name)
    end
  end,
})

return silue

