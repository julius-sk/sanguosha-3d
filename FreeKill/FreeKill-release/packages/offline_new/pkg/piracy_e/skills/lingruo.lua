local lingruo = fk.CreateSkill {
  name = "lingruo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["lingruo"] = "凌弱",
  [":lingruo"] = "锁定技，当你对一名角色造成伤害后，你获得其一张牌。",

  ["#lingruo-prey"] = "凌弱：获得 %dest 一张牌",
}

lingruo:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lingruo.name) and
      not data.to:isNude() and
      not (data.to == player and #player:getCardIds("e") == 0)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = data.to == player and "e" or "he",
      skill_name = lingruo.name,
      prompt = "#lingruo-prey::" .. data.to.id,
    })
    room:obtainCard(player, id, false, fk.ReasonPrey, player, lingruo.name)
  end,
})

return lingruo
