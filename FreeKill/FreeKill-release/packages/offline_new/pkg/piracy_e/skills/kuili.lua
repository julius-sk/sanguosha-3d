
local kuili = fk.CreateSkill {
  name = "ofl__kuili",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__kuili"] = "溃离",
  [":ofl__kuili"] = "锁定技，当你受到伤害后，若伤害来源有装备栏被废除，其选择一个恢复。",

  ["#ofl__kuili-resume"] = "溃离：恢复一个装备栏",
}

kuili:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuili.name) and
      data.from and not data.from.dead and
      table.find(data.from.sealedSlots, function (slot)
        return slot ~= Player.HandSlot and slot ~= Player.JudgeSlot
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slots = table.simpleClone(data.from.sealedSlots)
    table.removeOne(slots, Player.HandSlot)
    table.removeOne(slots, Player.JudgeSlot)
    local choice = room:askToChoice(data.from, {
      choices = slots,
      skill_name = kuili.name,
      prompt = "#ofl__kuili-resume",
    })
    room:resumePlayerArea(data.from, { choice })
  end,
})

return kuili
