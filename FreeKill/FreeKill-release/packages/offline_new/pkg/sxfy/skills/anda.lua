local anda = fk.CreateSkill {
  name = "sxfy__anda",
}

Fk:loadTranslationTable {
  ["sxfy__anda"] = "谙达",
  [":sxfy__anda"] = "每轮限一次，当一名角色进入濒死状态时，你可以令伤害来源交给其一张牌，否则该角色回复1点体力。",

  ["#sxfy__anda-invoke"] = "谙达：你可以令 %src 交给 %dest 一张牌，否则 %dest 回复1点体力",
  ["#sxfy__anda-give"] = "谙达：交给 %dest 一张牌，否则其回复1点体力",
}

anda:addEffect(fk.EnterDying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(anda.name) and player:usedSkillTimes(anda.name, Player.HistoryRound) == 0 and
      data.damage and data.damage.from and not data.damage.from.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = anda.name,
      prompt = "#sxfy__anda-invoke:"..data.damage.from.id..":"..target.id,
    }) then
      event:setCostData(self, { tos = { data.damage.from }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.damage.from ~= target and not data.damage.from:isNude() then
      local card = room:askToCards(data.damage.from, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = anda.name,
        cancelable = true,
        prompt = "#sxfy__anda-give::"..target.id,
      })
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonGive, anda.name, nil, false, data.damage.from)
        return
      end
    end
    if target.dead then return end
    room:recover{
      who = target,
      num = 1,
      recoverBy = player,
      skillName = anda.name,
    }
  end,
})

return anda
