local wd__fuchou = fk.CreateSkill {
  name = "wd__fuchou"
}

Fk:loadTranslationTable{
  ['wd__fuchou'] = '负仇',
  ['#wd__fuchou-invoke'] = '负仇：你可以交给 %dest 一张牌令此【杀】对你无效，结束阶段你需对其使用【杀】或失去体力',
  ['@@wd__fuchou-turn'] = '负仇',
  ['#wd__fuchou_delay'] = '负仇',
  ['#wd__fuchou-use'] = '负仇：你需对 %dest 使用【杀】，否则失去1点体力',
  [':wd__fuchou'] = '当你成为【杀】的目标时，你可以将一张牌交给此【杀】的使用者，令此【杀】对你无效且你至其距离视为1直到回合结束，若如此做，此回合的结束阶段，你摸一张牌，然后你需对其使用【杀】，否则你失去1点体力。',
}

wd__fuchou:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__fuchou) and data.card.trueName == "slash" 
      and not player.room:getPlayerById(data.from).dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local card = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      pattern = ".",
      prompt = "#wd__fuchou-invoke::" .. data.from,
      skill_name = wd__fuchou.name,
      cancelable = true
    })
    if #card > 0 then
      event:setCostData(self, card[1])
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = room:getPlayerById(data.from)
    room:obtainCard(from, event:getCostData(self), false, fk.ReasonGive)
    local mark = player:getMark("@@wd__fuchou-turn")
    if mark == 0 then mark = {} end
    table.insertIfNeed(mark, data.from)
    room:setPlayerMark(player, "@@wd__fuchou-turn", mark)
    table.insertIfNeed(data.nullifiedTargets, player.id)
  end,
})

wd__fuchou:addEffect(fk.EventPhaseStart, {
  name = "#wd__fuchou_delay",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wd__fuchou) and target.phase == Player.Finish and player:getMark("@@wd__fuchou-turn") ~= 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, wd__fuchou.name)
    for _, id in ipairs(player:getMark("@@wd__fuchou-turn")) do
      if player.dead then return end
      local to = room:getPlayerById(id)
      if to.dead then
        room:loseHp(player, 1, wd__fuchou.name)
      else
        local use = room:askToUseCard(player, {
          pattern = "slash",
          prompt = "#wd__fuchou-use::" .. to.id,
          cancelable = true,
          extra_data = { exclusive_targets = {to.id} }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        else
          room:loseHp(player, 1, wd__fuchou.name)
        end
      end
    end
  end,
})

wd__fuchou:addEffect('distance', {
  name = "#wd__fuchou_distance",
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark("@@wd__fuchou-turn"), to.id) then
      return 1
    end
  end,
})

return wd__fuchou
