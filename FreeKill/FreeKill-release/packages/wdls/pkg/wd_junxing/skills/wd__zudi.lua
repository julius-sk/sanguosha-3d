local wd__zudi = fk.CreateSkill {
  name = "wd__zudi"
}

Fk:loadTranslationTable{
  ['wd__zudi'] = '阻敌',
  ['@@wd__zudi'] = '阻敌',
  ['#wd__zudi-choose'] = '阻敌：选择一名角色，当你或其成为【杀】的目标时，你可以弃置一张牌或失去1点体力取消之，然后视为对使用者使用【决斗】',
  ['#wd__zudi-invoke'] = '阻敌：你可以弃置一张牌或失去1点体力，取消对 %src 使用的【杀】，并视为对 %arg 使用【决斗】',
  ['#wd__zudi2-invoke'] = '阻敌：你可以弃置一张牌或失去1点体力，取消对 %src 使用的【杀】',
  ['#wd__zudi-discard'] = '阻敌：你需弃置一张牌，否则失去1点体力',
  [':wd__zudi'] = '准备阶段，你可以选择一名其他角色。直到你下回合开始，当你或该角色成为【杀】的目标时，你可以弃置一张牌或失去1点体力，取消所有目标，然后视为对此【杀】的使用者使用【决斗】。',
}

wd__zudi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player)
    return target == player and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player)
    local room = player.room
    local to = room:askToChoosePlayers(player, { targets = table.map(room:getOtherPlayers(player), function(p) return p.id end), min_num = 1, max_num = 1, prompt = "#wd__zudi-choose", skill_name = wd__zudi.name })
    if #to > 0 then
      event:setCostData(self, to[1])
      return true
    end
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    local mark = player:getMark("@@wd__zudi")
    if mark == 0 then mark = {} end
    table.insertIfNeed(mark, player.id)
    room:setPlayerMark(player, "@@wd__zudi", mark)

    local to = room:getPlayerById(event:getCostData(self))
    mark = to:getMark("@@wd__zudi")
    if mark == 0 then mark = {} end
    table.insertIfNeed(mark, player.id)
    room:setPlayerMark(to, "@@wd__zudi", mark)
  end,
})

wd__zudi:addEffect(fk.TargetConfirming, {
  can_trigger = function(self, event, target, player, data)
    return data.card.trueName == "slash" and target:getMark("@@wd__zudi") ~= 0 and table.contains(target:getMark("@@wd__zudi"), player.id)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local prompt
    if data.from and not room:getPlayerById(data.from).dead and data.from ~= player.id then
      prompt = "#wd__zudi-invoke:"..target.id..":"..data.from
    else
      prompt = "#wd__zudi2-invoke:"..target.id
    end
    return room:askToSkillInvoke(player, { skill_name = wd__zudi.name, prompt = prompt })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isNude() then
      room:loseHp(player, 1, wd__zudi.name)
    else
      if #room:askToDiscard(player, { min_num = 1, max_num = 1, include_equip = true, skill_name = wd__zudi.name, prompt = "#wd__zudi-discard" }) == 0 then
        room:loseHp(player, 1, wd__zudi.name)
      end
    end

    AimGroup:cancelTarget(data, target.id)

    if not player.dead and data.from and not room:getPlayerById(data.from).dead and data.from ~= player.id then
      room:useVirtualCard("duel", nil, player, room:getPlayerById(data.from), wd__zudi.name)
    end
    return true
  end,
})

wd__zudi:addEffect(fk.EventPhaseChanging, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@wd__zudi") ~= 0 and table.contains(player:getMark("@@wd__zudi"), player.id) and
      data.from == Player.RoundStart
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@@wd__zudi") ~= 0 and table.contains(p:getMark("@@wd__zudi"), player.id) then
        local mark = p:getMark("@@wd__zudi")
        table.removeOne(mark, player.id)
        if #mark == 0 then mark = 0 end
        room:setPlayerMark(p, "@@wd__zudi", mark)
      end
    end
  end,
})

return wd__zudi
