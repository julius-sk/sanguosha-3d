local mouQiaoshi = fk.CreateSkill({
  name = "os_mou__qiaoshi",
})

Fk:loadTranslationTable{
  ["os_mou__qiaoshi"] = "樵拾",
  [":os_mou__qiaoshi"] = "每回合限一次，你受到其他角色造成的伤害后，伤害来源选择：1.令你回复等同此次伤害值的体力，其摸两张牌；2.你摸两张牌且手牌上限+1。",

  ["#os_mou__qiaoshi-invoke"] = "樵拾：你可以令%src回复%arg点体力，然后你摸两张牌，否则其摸两张牌且手牌上限+1",

  ["os_mou__qiaoshi_yes"] = "令%src回复%arg点体力，然后你摸两张牌",
  ["os_mou__qiaoshi_no"] = "%src摸两张牌且手牌上限+1",

  ["$os_mou__qiaoshi1"] = "乱世逢君，望君垂怜。",
  ["$os_mou__qiaoshi2"] = "采樵之遇，还请珍重前缘。",
}

mouQiaoshi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(mouQiaoshi.name) and
      player:usedSkillTimes(mouQiaoshi.name) == 0 and
      player:isWounded() and
      data.from and
      data.from ~= player and
      not data.from.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local skillName = mouQiaoshi.name
    local from = data.from ---@cast from -nil
    local room = player.room
    local num = math.min(data.damage, player:getLostHp())
    local choices = {"os_mou__qiaoshi_yes:" .. player.id .. "::" .. num, "os_mou__qiaoshi_no:" .. player.id}
    if not player:isWounded() then table.remove(choices, 1) end
    local choice = room:askToChoice(from, {
      choices = choices,
      skill_name = mouQiaoshi.name,
    })
    if choice:startsWith("os_mou__qiaoshi_yes") then
      if player:isWounded() then
        room:recover({
          who = player,
          num = num,
          recoverBy = from,
          skillName = skillName
        })
      end
      if not from.dead then
        from:drawCards(2, skillName)
      end
    else
      player:drawCards(2, skillName)
      room:addPlayerMark(player, MarkEnum.AddMaxCards, 1)
    end
  end,
})

return mouQiaoshi
