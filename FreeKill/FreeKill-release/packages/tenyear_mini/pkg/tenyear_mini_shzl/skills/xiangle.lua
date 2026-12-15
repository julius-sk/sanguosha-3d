
local xiangle = fk.CreateSkill {
  name = "ty_m__xiangle",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__xiangle"] = "享乐",
  [":ty_m__xiangle"] = "锁定技，当你成为一名角色使用伤害牌的目标后，除非该角色弃置一张基本牌，否则此牌对你无效。",

  ["#ty_m__xiangle-discard"] = "享乐：你须弃置一张基本牌，否则此牌对 %src 无效",

  ["$ty_m__xiangle1"] = "打打杀杀，真没意思。",
  ["$ty_m__xiangle2"] = "我爸爸是刘备！",
}

xiangle:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiangle.name) and
      data.card.is_damage_card
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.from.dead or #room:askToDiscard(data.from, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = xiangle.name,
      cancelable = true,
      pattern = ".|.|.|.|.|basic",
      prompt = "#ty_m__xiangle-discard:"..player.id,
    }) == 0 then
      data:setNullified(player)
    end
  end,
})

return xiangle
