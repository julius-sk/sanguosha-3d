local wd__yijian = fk.CreateSkill {
  name = "wd__yijian"
}

Fk:loadTranslationTable{
  ['wd__yijian'] = '遗荐',
  ['#wd__yijian-choose'] = '遗荐：你可以令一名角色获得〖恳谏〗和〖遗荐〗',
  [':wd__yijian'] = '当你死亡时，你可以令一名其他角色获得〖恳谏〗和〖遗荐〗。',
}

wd__yijian:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__yijian.name, false, true)
  end,
  on_cost = function(self, event, target, player, data)
    local to = player.room:askToChoosePlayers(player, {
      targets = table.map(player.room:getOtherPlayers(player), function (p) return p end),
      min_num = 1,
      max_num = 1,
      prompt = "#wd__yijian-choose",
      skill_name = wd__yijian.name
    })
    if #to > 0 then
      event:setCostData(skill, to[1].id)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:handleAddLoseSkills(player.room:getPlayerById(event:getCostData(skill)), "wd__kenjian|wd__yijian", nil, true, false)
  end,
})

return wd__yijian
