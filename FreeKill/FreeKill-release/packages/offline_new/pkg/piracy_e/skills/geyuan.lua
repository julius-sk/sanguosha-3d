local geyuan = fk.CreateSkill {
  name = "ofl__geyuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__geyuan"] = "割圆",
  [":ofl__geyuan"] = "锁定技，当你使用〖解术〗牌指定目标后，你记录之，若记录的连续两个目标与你的距离：不同，你弃两张牌；" ..
  "相同，你摸两张牌。然后重置此技能记录的目标。",

  ["@[list]ofl__geyuan"] = "割圆",
}

geyuan:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(geyuan.name) and
      data.card:getMark("@@ofl__jieshu-round") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "@[list]ofl__geyuan", data.to)
    local tos = player:getTableMark("@[list]ofl__geyuan")
    if #tos == 2 then
      room:setPlayerMark(player, "@[list]ofl__geyuan", 0)
      if player:distanceTo(tos[1]) ~= player:distanceTo(tos[2]) then
        local cards = room:askToDiscard(player, {
          min_num = 2,
          max_num = 2,
          include_equip = true,
          skill_name = geyuan.name,
          cancelable = false,
          skip = true,
        })
        room:addTableMark(player, "ofl__gusuan", { tos, #cards })
        room:throwCard(cards, geyuan.name, player, player)
      else
        room:addTableMark(player, "ofl__gusuan", { tos, 0 })
        player:drawCards(2, geyuan.name)
      end
    end
  end,
})

geyuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@[list]ofl__geyuan", 0)
end)

return geyuan
