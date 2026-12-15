
local langmie = fk.CreateSkill {
  name = "ty_m__langmie",
}

Fk:loadTranslationTable{
  ["ty_m__langmie"] = "狼灭",
  [":ty_m__langmie"] = "其他角色的结束阶段，你可以执行符合条件的任意项："..
  "若其本本回合使用过至少两张相同类别的牌，你可以弃置一张牌并摸两张牌；"..
  "若其本回合造成过至少2点伤害，你可以弃置一张牌，对其造成1点伤害。",

  ["#ty_m__langmie-draw"] = "狼灭：你可以弃置一张牌，摸两张牌",
  ["#ty_m__langmie-damage"] = "狼灭：你可以弃置一张牌，对 %dest 造成1点伤害",

  ["$ty_m__langmie1"] = "狼性凶残，不得不灭！",
  ["$ty_m__langmie2"] = "贪狼环伺，眈眈相向，灭之方可除虑。",
}

langmie:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(langmie.name) and target ~= player and target.phase == Player.Finish and
      not player:isNude() then
      local choices = {}
      local count = {}
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        if use.from == target then
          count[use.card.type] = (count[use.card.type] or 0) + 1
        end
      end, Player.HistoryTurn)
      if next(count) then
        for _, v in pairs(count) do
          if v > 1 then
            table.insert(choices, "draw")
            break
          end
        end
      end
      if not target.dead then
        local n = 0
        player.room.logic:getActualDamageEvents(1, function(e)
          if e.data.from == target then
            n = n + e.data.damage
            if n > 1 then
              return true
            end
          end
        end, Player.HistoryTurn)
        if n > 1 then
          table.insert(choices, "damage")
        end
      end
      if #choices > 0 then
        event:setCostData(self, { choices = choices })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choices
    if table.contains(choices, "draw") then
      local card = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = langmie.name,
        cancelable = true,
        prompt = "#ty_m__langmie-draw",
        skip = true,
      })
      if #card > 0 then
        event:setCostData(self, { cards = card, choice = "draw", choices = choices })
        return true
      end
    else
      local card = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = langmie.name,
        cancelable = true,
        prompt = "#ty_m__langmie-damage::"..target.id,
        skip = true,
      })
      if #card > 0 then
        event:setCostData(self, { tos = { target }, cards = card, choice = "damage" })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:throwCard(dat.cards, langmie.name, player, player)
    if dat.choice == "draw" then
      if player.dead then return end
      player:drawCards(2, langmie.name)
      if player.dead then return end
    elseif not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = langmie.name,
      }
      return
    end
    if table.contains(dat.choices, "damage") and
      not player:isNude() and not target.dead and
      #room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = langmie.name,
        prompt = "#ty_m__langmie-damage::"..target.id,
        cancelable = true,
      }) > 0 then
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          skillName = langmie.name,
        }
      end
    end
  end,
})

return langmie
