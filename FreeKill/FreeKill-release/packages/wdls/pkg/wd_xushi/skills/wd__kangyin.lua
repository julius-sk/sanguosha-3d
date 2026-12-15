local wd__kangyin = fk.CreateSkill {
  name = "wd__kangyin"
}

Fk:loadTranslationTable{
  ['wd__kangyin'] = '亢音',
  ['#wd__kangyin-choose'] = '亢音：你可以令至多%arg名角色各摸一张牌',
  [':wd__kangyin'] = '出牌阶段限一次，你可以失去1点体力并弃置一名其他角色的一张牌。若此牌为：<br>基本牌，你可以令至多X名角色各摸一张牌；<br>非基本牌，你至其他角色距离-X且你使用【杀】目标上限+X直到回合结束。（X为你已损失体力值）',
}

wd__kangyin:addEffect('active', {
  anim_type = "offensive",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wd__kangyin.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return false
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player.id and not Fk:currentRoom():getPlayerById(to_select):isNude()
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "he",
      skill_name = wd__kangyin.name
    })
    room:loseHp(player, 1, wd__kangyin.name)
    room:throwCard({id}, wd__kangyin.name, target, player)
    if player.dead then return end
    if Fk:getCardById(id).type == Card.TypeBasic then
      local tos = room:askToChoosePlayers(player, {
        targets = table.map(room:getAlivePlayers(), function (p) return p.id end),
        min_num = 1,
        max_num = player:getLostHp(),
        prompt = "#wd__kangyin-choose:::"..player:getLostHp(),
        skill_name = wd__kangyin.name
      })
      if #tos > 0 then
        table.forEach(tos, function(p) room:getPlayerById(p):drawCards(1, wd__kangyin.name) end)
      end
    else
      room:addPlayerMark(player, "wd__kangyin-turn", 1)
    end
  end,
})

wd__kangyin:addEffect('targetmod', {
  extra_target_func = function(self, player, skillName)
    if skillName == "slash_skill" and player:getMark("wd__kangyin-turn") > 0 then
      return player:getLostHp()
    end
  end,
})

wd__kangyin:addEffect('distance', {
  correct_func = function(self, from, to)
    if from:getMark("wd__kangyin-turn") > 0 then
      return -from:getLostHp()
    end
  end,
})

return wd__kangyin
