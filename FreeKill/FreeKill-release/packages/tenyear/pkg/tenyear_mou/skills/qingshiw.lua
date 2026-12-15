
local qingshiw = fk.CreateSkill {
  name = "qingshiw",
}

Fk:loadTranslationTable {
  ["qingshiw"] = "清势",
  [":qingshiw"] = "你使用手牌结算完成后，若你手牌中没有【杀】，则你可以视为对本回合未受到伤害的一名其他角色使用一张【杀】（无距离限制）。"..
  "若如此做，结束阶段，本回合因此受伤的角色可以对你使用一张【杀】。",

  ["#qingshiw-choose"] = "清势：你可以视为对一名角色使用【杀】，结束阶段因此受伤的角色可以对你使用【杀】",
  ["#qingshiw-slash"] = "清势：你可以对 %src 使用一张【杀】",

  ["$qingshiw1"] = "",
  ["$qingshiw2"] = "",
}

qingshiw:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(qingshiw.name) and
      data:isUsingHandcard(player) and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).trueName == "slash"
      end) then
      local targets = table.filter(player.room:getOtherPlayers(player, false), function (p)
        return not player:isProhibited(p, Fk:cloneCard("slash", nil, nil, qingshiw.name))
      end)
      if #targets > 0 then
        player.room.logic:getActualDamageEvents(1, function (e)
          table.removeOne(targets, e.data.to)
        end, Player.HistoryTurn)
        if #targets > 0 then
          event:setCostData(self, { extra_data = targets })
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getCostData(self).extra_data
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = qingshiw.name,
      prompt = "#qingshiw-choose",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local use = room:useVirtualCard("slash", nil, player, event:getCostData(self).tos, qingshiw.name, true)
    if use and use.damageDealt and not player.dead then
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        if use.damageDealt[p] then
          room:addTableMarkIfNeed(player, "qingshiw-turn", p)
        end
      end
    end
  end,
})

qingshiw:addEffect(fk.EventPhaseStart, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(qingshiw.name) and target.phase == Player.Finish and
      table.find(player:getTableMark("qingshiw-turn"), function (p)
        return not p.dead
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = player:getTableMark("qingshiw-turn")
    room:sortByAction(targets)
    room:setPlayerMark(player, "qingshiw-turn", 0)
    for _, p in ipairs(targets) do
      if not p.dead then
        local use = room:askToUseCard(p, {
          skill_name = qingshiw.name,
          pattern = "slash",
          prompt = "#qingshiw-slash:"..player.id,
          extra_data = {
            bypass_distances = true,
            bypass_times = true,
            exclusive_targets = { player.id },
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
          if player.dead then return end
        end
      end
    end
  end,
})

return qingshiw
