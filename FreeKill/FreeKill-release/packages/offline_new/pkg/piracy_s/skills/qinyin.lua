local qinyin = fk.CreateSkill {
  name = "ofl3__qinyin",
}

Fk:loadTranslationTable{
  ["ofl3__qinyin"] = "琴音",
  [":ofl3__qinyin"] = "弃牌阶段结束时，你可以令所有角色各失去1点体力或各回复1点体力。",

  ["$ofl3__qinyin1"] = "（急促的琴声、燃烧声）",
  ["$ofl3__qinyin2"] = "（舒缓的琴声）",
}

qinyin:addEffect(fk.EventPhaseEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qinyin.name) and player.phase == Player.Discard
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "loseHp", "Cancel" }
    if not table.every(room.alive_players, function (p)
      return not p:isWounded()
    end) then
      table.insert(choices, 1, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = qinyin.name,
      prompt = "#qinyin-choice",
      all_choices = { "loseHp", "recover", "Cancel" },
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = table.simpleClone(room.alive_players), choice = choice }) -- mute，所以tos也没有作用
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if event:getCostData(self).choice == "recover" then
      room:notifySkillInvoked(player, qinyin.name, "support", table.simpleClone(room.alive_players))
      player:broadcastSkillInvoke(qinyin.name, 2)
      for _, p in ipairs(room:getAlivePlayers()) do
        if not p.dead then
          room:recover{
            who = p,
            num = 1,
            recoverBy = player,
            skillName = qinyin.name
          }
        end
      end
    else
      room:notifySkillInvoked(player, qinyin.name, "offensive", table.simpleClone(room.alive_players))
      player:broadcastSkillInvoke(qinyin.name, 1)
      for _, p in ipairs(room:getAlivePlayers()) do
        if not p.dead then
          room:loseHp(p, 1, qinyin.name)
        end
      end
    end
  end,
})

return qinyin
