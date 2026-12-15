local dudang = fk.CreateSkill {
  name = "os__dudang",
}

Fk:loadTranslationTable{
  ["os__dudang"] = "独当",
  [":os__dudang"] = "出牌阶段开始时，你可以弃置任意张手牌，本阶段你使用的第一张【杀】无距离限制且可以多选择X个目标（X为你弃置的手牌数）。" ..
  "你使用【杀】造成伤害时，若目标在你的攻击范围内，此【杀】伤害+1；若在攻击范围外，你获得其一张牌。" ..
  "结束阶段，你摸X张牌（X为其他角色本回合失去牌的数量且至多为3）。",

  ["#os__dudang-discard"] = "独当：你可以弃置任意张手牌，本阶段使用第一张【杀】可以多选择等量个目标",
  ["#os__dudang-target"] = "独当：你可以为此【杀】额外选择至多%arg名目标",
  ["@os__dudang-phase"] = "独当",
  ["#os__dudang-gain"] = "独当：获得 %dest 的一张牌",

  ["$os__dudang1"] = "为卒自当尽勇，为将当吓一方！",
  ["$os__dudang2"] = "非吾惧战畏死，唯惧死无益于国耳！",
}

dudang:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(dudang.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      skill_name = dudang.name,
      prompt = "#os__dudang-discard",
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards ---@cast cards -nil
    room:setPlayerMark(player, "@os__dudang-phase", #cards)
    room:throwCard(cards, dudang.name, player, player)
  end,
})

dudang:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return player:hasSkill(dudang.name) and
      player:getMark("@os__dudang-phase") > 0 and
      card and card.trueName == "slash"
  end,
})

dudang:addEffect(fk.AfterCardUseDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dudang.name) and
      data.card.trueName == "slash" and player:getMark("@os__dudang-phase") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = player:getMark("@os__dudang-phase")
    room:setPlayerMark(player, "@os__dudang-phase", 0)
    local targets = data:getExtraTargets({ bypass_times = true, bypass_distances = true })
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = math.min(x, #targets),
      skill_name = dudang.name,
      prompt = "#os__dudang-target:::" .. x,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, to in ipairs(event:getCostData(self).tos) do
      data:addTarget(to)
    end
  end,
})

dudang:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(dudang.name) or data.card.trueName ~= "slash" or not data.by_user then
      return false
    end
    return player:inMyAttackRange(data.to) or not data.to:isNude()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:inMyAttackRange(data.to) then
      data:changeDamage(1)
    elseif not data.to:isNude() then
      local card = room:askToChooseCard(player, {
        target = data.to,
        flag = "he",
        skill_name = dudang.name,
        prompt = "#os__dudang-gain::" .. data.to.id,
      })
      room:obtainCard(player, card, true, fk.ReasonPrey, data.to, dudang.name)
    end
  end,
})

dudang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(dudang.name) and player.phase == Player.Finish then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from and move.from ~= player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                n = n + 1
              end
            end
          end
        end
        return n >= 3
      end, Player.HistoryTurn)
      if n > 0 then
        event:setCostData(self, { n = n })
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(math.min(3, event:getCostData(self).n), dudang.name)
  end,
})


return dudang
