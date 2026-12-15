
local duoqi = fk.CreateSkill{
  name = "ofl__duoqi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__duoqi"] = "夺炁",
  [":ofl__duoqi"] = "锁定技，一号位首个回合开始前，你执行一个不能使用延时锦囊牌的额外出牌阶段。"..
  "你每回合对一名角色首次造成伤害后，你获得其一张牌。",

  ["$ofl__duoqi1"] = "便以弹指之力，一试汝之成色。",
  ["$ofl__duoqi2"] = "便以汝之骸骨，筑吾冠世威名。",
}

duoqi:addEffect(fk.RoundStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(duoqi.name) and player.room:getBanner("RoundCount") == 1
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, duoqi.name, { Player.Play })
  end,
})

duoqi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.reason == duoqi.name
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "ofl__duoqi_extra-turn", 1)
  end,
})

duoqi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("ofl__duoqi_extra-turn") > 0 and card.sub_type == Card.SubtypeDelayedTrick
  end,
})

duoqi:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(duoqi.name) then
      local mark = player:getTableMark("ofl__duoqi_damage-turn")
      if mark[tostring(data.to.id)] == nil then
        player.room.logic:getActualDamageEvents(1, function(e)
          local damage = e.data
          if player == damage.from and data.to == damage.to then
            mark[tostring(data.to.id)] = e.id
            player.room:setPlayerMark(player, "ofl__duoqi_damage-turn", mark)
            return true
          end
        end, Player.HistoryTurn)
      end
      return mark[tostring(data.to.id)] == player.room.logic:getCurrentEvent().id
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.to:isNude() then return end
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = duoqi.name
    })
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, duoqi.name, nil, false, player)
  end,
})

return duoqi
