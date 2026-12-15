local shiyu = fk.CreateSkill {
  name = "shiyuw",
}

Fk:loadTranslationTable{
  ["shiyuw"] = "识预",
  [":shiyuw"] = "每轮限一次，其他角色的回合开始时，你可以秘密猜测每种类型的牌本回合内是否被该角色使用，"..
  "此回合结束时，你每猜对一种，你获得其一张牌并防止其本轮下次对你造成的伤害；每猜错一种，你与其依次对对方造成1点伤害。"..
  "若你全部猜对，本轮此技能可使用次数+1。",

  ["#shiyuw-invoke"] = "识预：你可以猜测 %dest 本回合使用牌的类型，回合结束执行效果",
  ["#shiyuw-prey"] = "识预：获得 %dest %arg张牌",

  ["$shiyuw1"] = "观其行，知其谋，详其貌，断其骨。",
  ["$shiyuw2"] = "钟会之辈，利口覆邦，其心难测。",
}

shiyu:addEffect(fk.TurnStart, {
  anim_type = "control",
  max_round_use_time = function(self, player)
    return 1 + player:getMark("shiyuw-round")
  end,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and not target.dead and player:hasSkill(shiyu.name) and
      self:withinTimesLimit(player, Player.HistoryRound)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    --FIXME: UI待优化！
    local choices = room:askToChoices(player, {
      min_num = 1,
      max_num = 3,
      choices = { "basic", "trick", "equip" },
      skill_name = shiyu.name,
      prompt = "#shiyuw-invoke::"..target.id,
      cancelable = true,
    })
    if #choices > 0 then
      event:setCostData(self, { tos = { target }, extra_data = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "shiyuw-turn", event:getCostData(self).extra_data)
  end,
})

shiyu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(shiyu.name) and player:getMark("shiyuw-turn") ~= 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skillName = shiyu.name
    local types = player:getTableMark("shiyuw-turn")
    local right = 0
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      if e.data.from == target and table.removeOne(types, e.data.card:getTypeString()) then
        right = right + 1
        return #types == 0
      end
    end, Player.HistoryTurn)
    if right > 0 then
      room:addTableMarkIfNeed(player, "shiyuw_damage-round", target)
      if not target:isNude() then
        local cards = room:askToChooseCards(player, {
          target = target,
          min = right,
          max = right,
          flag = "he",
          skill_name = skillName,
          prompt = "#shiyuw-prey::"..target.id..":"..right,
        })
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, skillName, nil, false, player)
        if player.dead then return end
      end
    end
    local left = #types
    if left == 0 then
      room:addPlayerMark(player, "shiyuw-round", 1)
    else
      for _ = 1, left do
        if target.dead or player.dead then return end
        room:damage {
          from = player,
          to = target,
          damage = 1,
          skillName = skillName,
        }
        if target.dead or player.dead then return end
        room:damage {
          from = target,
          to = player,
          damage = 1,
          skillName = skillName,
        }
      end
    end
  end,
})

shiyu:addEffect(fk.DetermineDamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.from and
      table.contains(player:getTableMark("shiyuw_damage-round"), data.from)
  end,
  on_use = function(self, event, target, player, data)
    player.room:removeTableMark(player, "shiyuw_damage-round", data.from)
    data:preventDamage()
  end,
})

shiyu:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "shiyuw-round", 0)
  room:setPlayerMark(player, "shiyuw-turn", 0)
end)

return shiyu
