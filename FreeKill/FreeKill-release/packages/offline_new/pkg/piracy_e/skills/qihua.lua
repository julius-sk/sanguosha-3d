local qihua = fk.CreateSkill {
  name = "ofl__qihua",
}

Fk:loadTranslationTable{
  ["ofl__qihua"] = "启化",
  [":ofl__qihua"] = "每回合每项限一次，当其他角色受到伤害时，你可以失去等量体力防止之并获得等量“神格”；"..
  "当你受到伤害时，你可以获得等量“魔心”并令一名其他角色失去等量体力。",

  ["#ofl__qihua-invoke"] = "启化：你可以失去%arg点体力防止 %dest 受到的伤害，并获得等量“神格”",
  ["#ofl__qihua-choose"] = "启化：你可以获得%arg“魔心”，令一名其他角色失去等量体力",
  ["@ofl__shenge"] = "神格",
  ["@ofl__moxin"] = "魔心",
}

qihua:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(qihua.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = qihua.name,
      prompt = "#ofl__qihua-invoke::"..target.id..":"..data.damage,
    }) then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.damage
    data:preventDamage()
    room:loseHp(player, n, qihua.name)
    if not player.dead then
      room:addPlayerMark(player, "@ofl__shenge", n)
    end
  end,
})

qihua:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qihua.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = qihua.name,
      prompt = "#ofl__qihua-choose:::"..data.damage,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(player, "@ofl__moxin", data.damage)
    room:loseHp(to, data.damage, qihua.name, player)
  end,
})


return qihua
