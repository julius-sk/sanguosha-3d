local xuhe = fk.CreateSkill {
  name = "ofl__xuhe"
}

Fk:loadTranslationTable{
  ["ofl__xuhe"] = "虚吓",
  [":ofl__xuhe"] = "当你的【杀】被目标角色使用【闪】抵消时，你可以令其选择一项：1.受到你造成的1点伤害；2.本回合你对其造成的伤害+1。",

  ["#ofl__xuhe-invoke"] = "虚吓：你可以对 %dest 发动“虚吓”，令其选择一项",
  ["@@ofl__xuhe-turn"] = "虚吓 增伤",
  ["ofl__xuhe_dmg"] = "受到 %src 造成的1点伤害",
  ["ofl__xuhe_add"] = "本回合 %src 对你造成伤害+1",
}

xuhe:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuhe.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xuhe.name,
      prompt = "#ofl__xuhe-invoke::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(data.to, {
      choices = { "ofl__xuhe_dmg:" .. player.id, "ofl__xuhe_add:" .. player.id },
      skill_name = xuhe.name,
    })
    if choice:startsWith("ofl__xuhe_dmg") then
      room:damage{
        from = player,
        to = data.to,
        damage = 1,
        skill_name = xuhe.name,
      }
    else
      room:addTableMark(data.to, "@@ofl__xuhe-turn", player)
    end
  end,
})

xuhe:addEffect(fk.DamageCaused, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      table.contains(data.to:getTableMark("@@ofl__xuhe-turn"), player)
  end,
  on_use = function(self, event, target, player, data)
    local n = #table.filter(data.to:getTableMark("@@ofl__xuhe-turn"), function (p)
      return p == player
    end)
    data:changeDamage(n)
  end,
})

return xuhe
