
local xuanpan = fk.CreateSkill {
  name = "xuanpan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["xuanpan"] = "宣判",
  [":xuanpan"] = "锁定技，你登场时将手牌摸至十二张。隐藏效果！",
  --锁定技，一名敌方角色的回合结束时，若其本回合造成的伤害大于3点，你对其造成2点伤害；
  --若其本回合摸牌数大于七张，你摸两张牌；若其本回合回复的体力大于2点，你回复2点体力；
  --若你本回合因弃置而置入弃牌堆的牌大于三张，你弃置其两张手牌。

  ["#xuanpan-discard"] = "宣判：弃置 %dest 两张手牌",
}

xuanpan:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(xuanpan.name) and
      data.num < 12
  end,
  on_use = function (self, event, target, player, data)
    data.num = 12
  end,
})

xuanpan:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuanpan.name) and target:isEnemy(player)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choices = {}

    --若其本回合造成的伤害大于3点，你对其造成2点伤害
    local n = 0
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == target then
        n = n + e.data.damage
        if n > 3 then
          return true
        end
      end
    end, Player.HistoryTurn)
    if n > 3 then
      table.insert(choices, 1)
    end

    --若其本回合摸牌数大于七张，你摸两张牌
    n = 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.to == target and move.moveReason == fk.ReasonDraw then
          n = n + #move.moveInfo
          if n > 7 then
            return true
          end
        end
      end
    end, Player.HistoryTurn)
    if n > 7 then
      table.insert(choices, 2)
    end

    --若其本回合回复的体力大于2点，你回复2点体力
    n = 0
    room.logic:getEventsOfScope(GameEvent.Recover, 1, function (e)
      if e.data.who == target then
        n = n + e.data.num
        if n > 2 then
          return true
        end
      end
    end, Player.HistoryTurn)
    if n > 2 then
      table.insert(choices, 3)
    end

    --若你本回合因弃置而置入弃牌堆的牌大于三张，你弃置其两张手牌
    n = 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.from == player and move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              n = n + 1
              if n > 3 then
                return true
              end
            end
          end
        end
      end
    end, Player.HistoryTurn)
    if n > 3 then
      table.insert(choices, 4)
    end

    for _, choice in ipairs(choices) do
      if choice == 1 then
        if not target.dead then
          room:damage{
            from = player,
            to = target,
            damage = 2,
            skillName = xuanpan.name,
          }
          if player.dead then return end
        end
      elseif choice == 2 then
        player:drawCards(2, xuanpan.name)
        if player.dead then return end
      elseif choice == 3 then
        room:recover{
          who = player,
          num = 2,
          recoverBy = player,
          skillName = xuanpan.name,
        }
        if player.dead then return end
      elseif choice == 4 then
        if not target:isKongcheng() then
          local cards = room:askToChooseCards(player, {
            target = target,
            min = 2,
            max = 2,
            flag = "h",
            skill_name = xuanpan.name,
            prompt = "#xuanpan-discard::"..target.id,
          })
          room:throwCard(cards, xuanpan.name, target, player)
        end
      end
    end
  end,
})

return xuanpan
