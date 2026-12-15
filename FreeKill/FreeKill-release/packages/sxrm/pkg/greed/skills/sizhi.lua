
local sizhi = fk.CreateSkill {
  name = "sizhi",
}

Fk:loadTranslationTable{
  ["sizhi"] = "死志",
  [":sizhi"] = "准备阶段或当你受到伤害后，你可以摸两张牌并拼点：除非赢的拼点牌为红色，否则须重复此流程；然后此回合结束阶段，你失去没赢次数点体力。",

  ["#sizhi-invoke"] = "死志：摸两张牌并拼点，重复此流程直到赢的拼点牌为红色",
  ["#sizhi-choose"] = "死志：选择一名角色与其拼点",
  ["@sizhi-turn"] = "死志",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = sizhi.name,
      prompt = "#sizhi-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    while not player.dead do
      player:drawCards(2, sizhi.name)
      local targets = table.filter(room:getAlivePlayers(false), function(p)
        return player:canPindian(p, true)
      end)
      if player.dead or #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = sizhi.name,
        prompt = "#sizhi-choose",
        cancelable = false,
      })[1]
      local pindian = player:pindian({ to }, sizhi.name)
      if player.dead then return end
      local winner = pindian.results[to].winner
      if winner ~= player then
        room:addPlayerMark(player, "@sizhi-turn", 1)
      end
      if winner then
        local card
        if winner == player then
          card = pindian.fromCard
        else
          card = pindian.results[to].toCard
        end
        if card and card.color == Card.Red then
          return
        end
      end
    end
  end,
}

sizhi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sizhi.name) and player.phase == Player.Start
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

sizhi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

sizhi:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(sizhi.name) and target.phase == Player.Finish and
      player:getMark("@sizhi-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@sizhi-turn")
    room:setPlayerMark(player, "@sizhi-turn", 0)
    room:loseHp(player, n, sizhi.name, player)
  end,
})

return sizhi
