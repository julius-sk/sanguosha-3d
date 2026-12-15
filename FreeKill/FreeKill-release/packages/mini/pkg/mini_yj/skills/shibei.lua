local shibei = fk.CreateSkill {
  name = "mini__shibei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__shibei"] = "矢北",
  [":mini__shibei"] = "锁定技，当你受到伤害后，若你此回合受到的伤害次数为：1.你回复1点体力；2.随机弃置你和伤害来源各一张牌；3.你失去所有体力。",

  ["$mini__shibei1"] = "别妄想让我说出一个降字。",
  ["$mini__shibei2"] = "吾头可断，腰不可折。",
}

shibei:addEffect(fk.Damaged, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shibei.name) then
      local n = #player.room.logic:getActualDamageEvents(4, function (e)
        return e.data.to == player
      end, Player.HistoryTurn)
      if n < 4 and n > 0 then
        if n == 1 then
          event:setCostData(self, {choice = "recover"})
          return player:isWounded()
        elseif n == 2 then
          event:setCostData(self, {choice = "discard"})
          return not (player:isNude() and (not data.from or data.from:isNude()))
        elseif n == 3 then
          event:setCostData(self, {choice = "loseHp"})
          return player.hp > 0
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(shibei.name)
    local choice = event:getCostData(self).choice
    if choice == "recover" then
      room:notifySkillInvoked(player, shibei.name, "defensive")
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = shibei.name,
      }
    elseif choice == "discard" then
      room:notifySkillInvoked(player, shibei.name, "control")
      local targets = {player}
      if data.from then table.insert(targets, data.from) end
      room:sortByAction(targets)
      for _, t in ipairs(targets) do
        if t:isAlive() and not t:isNude() then
          local c = room:tableRandomPick(t:getCardIds("he"))
          room:throwCard(c, shibei.name, t, player)
        end
      end
    elseif choice == "loseHp" then
      room:notifySkillInvoked(player, shibei.name, "negative")
      room:loseHp(player, player.hp, shibei.name)
    end
  end,
})

return shibei
