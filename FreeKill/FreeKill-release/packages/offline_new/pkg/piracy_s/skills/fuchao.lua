local fuchao = fk.CreateSkill{
  name = "ofl__fuchao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__fuchao"] = "覆巢",
  [":ofl__fuchao"] = "锁定技，每轮结束时，你与已横置的角色各摸一张牌，然后已横置的角色弃置两张牌。"..
  "你使用基本牌后，横置当前回合角色。",

  ["$ofl__fuchao1"] = "覆巢之下无完卵，只恨羽翼尚轻，难渡青云。",
  ["$ofl__fuchao2"] = "今日之祸，岂得久活，何赖知肉味乎？",
}

fuchao:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(fuchao.name) and data.card.type == Card.TypeBasic then
      local to = player.room:getCurrent()
      return to and not (to.dead or to.chained)
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { player.room.current } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room.current:setChainState(true)
  end,
})

fuchao:addEffect(fk.RoundEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fuchao.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p == player or p.chained
    end)
    room:sortByAction(targets, player)
    event:setCostData(self, { tos = targets })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room

    ---@type ServerPlayer[]
    local targets = event:getCostData(self).tos

    for _, p in ipairs(targets) do
      if not p.dead then
        p:drawCards((p == player and p.chained) and 2 or 1, fuchao.name)
      end
    end
    for _, p in ipairs(targets) do
      if not p.dead and p.chained then
        room:askToDiscard(p, {
          min_num = 2,
          max_num = 2,
          include_equip = true,
          skill_name = fuchao.name,
          cancelable = false,
        })
      end
    end
  end,
})

return fuchao
