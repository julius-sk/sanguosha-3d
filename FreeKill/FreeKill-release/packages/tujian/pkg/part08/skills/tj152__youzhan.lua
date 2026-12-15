-- General: 族吴班 (tj152__zuwuban)
-- Skill: 诱战 (tj152__youzhan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/youzhan.lua

local tj152__youzhan = fk.CreateSkill {
  name = "tj152__youzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["tj152__youzhan"] = "诱战",
  [":tj152__youzhan"] = "锁定技，其他角色于你的回合失去牌后，你摸一张牌（此牌本回合不计入手牌上限），其本回合下次受到的伤害+1。结束阶段，若这些角色本回合未受伤，则摸X张牌（X为其本回合失去牌的次数且至多为3）。",

  ["@@tj152__youzhan-inhand-turn"] = "诱战",
  ["@tj152__youzhan-turn"] = "诱战",

}

tj152__youzhan:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj152__youzhan.name) and player.room.current == player then
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.from:isAlive() then
          for _, info in ipairs(move.moveInfo) do
            if
                (
                  info.fromArea == Card.PlayerHand or
                  info.fromArea == Card.PlayerEquip
                ) and
                (
                  move.to ~= move.from or
                  not table.contains({ Card.PlayerHand, Card.PlayerEquip }, move.toArea)
                )
            then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local targets = {}
    for _, move in ipairs(data) do
      if move.from and move.from ~= player and move.from:isAlive() then
        table.insertIfNeed(targets, move.from)
      end
    end
    player.room:sortByAction(targets)
    event:setCostData(self, { tos = targets })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      room:addPlayerMark(p, "@tj152__youzhan-turn", 1)
      room:addPlayerMark(p, "tj152__youzhan-turn", 1)
    end
    player:drawCards(1, tj152__youzhan.name, nil, "@@tj152__youzhan-inhand-turn")
  end,
})

tj152__youzhan:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player.room.current == player and target:getMark("@tj152__youzhan-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(target:getMark("@tj152__youzhan-turn"))
    player.room:setPlayerMark(target, "@tj152__youzhan-turn", 0)
  end,
})

tj152__youzhan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player.phase == Player.Finish and
        table.find(player.room.alive_players, function(p)
          return p:getMark("@tj152__youzhan-turn") > 0
        end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if p:getMark("tj152__youzhan-turn") > 0 and
          #room.logic:getActualDamageEvents(1, function(e)
            return e.data.to == p
          end) == 0 then
        p:drawCards(math.min(p:getMark("tj152__youzhan-turn"), 3), tj152__youzhan.name)
      end
    end
  end,
})

tj152__youzhan:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj152__youzhan-inhand-turn") > 0
  end,
})

return tj152__youzhan
