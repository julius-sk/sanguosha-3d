
local fenjif = fk.CreateSkill {
  name = "fenjif",
}

Fk:loadTranslationTable{
  ["fenjif"] = "分机",
  [":fenjif"] = "准备阶段，你可以令一名角色将至少X+2张牌置于其武将牌上（X为其有牌的区域数），称为“诱”。此回合结束时，其获得场上所有“诱”。",

  ["#fenjif-choose"] = "分机：你可以令一名角色将牌置为“诱”，此回合结束时其获得场上所有“诱”",
  ["#fenjif-ask"] = "分机：请将至少%arg张牌置为“诱”，此回合结束时你获得场上所有“诱”",
  ["$fazheng_lure"] = "诱",

  ["$fenjif1"] = "",
  ["$fenjif2"] = ""
}

fenjif:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenjif.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getAlivePlayers(false),
      min_num = 1,
      max_num = 1,
      prompt = "#fenjif-choose",
      skill_name = fenjif.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "fenjif-turn", 1)
    local n = 2
    for _, area in ipairs({ "h", "e", "j" }) do
      if #to:getCardIds(area) > 0 then
        n = n + 1
      end
    end
    local cards = room:askToCards(to, {
      min_num = n,
      max_num = 999,
      include_equip = true,
      skill_name = fenjif.name,
      prompt = "#fenjif-ask:::"..n,
      cancelable = false,
    })
    if #cards > 0 then
      to:addToPile("$fazheng_lure", cards, false, fenjif.name, to)
    end
  end,
})

fenjif:addEffect(fk.TurnEnd, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("fenjif-turn") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      table.insertTable(cards, p:getPile("$fazheng_lure"))
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, fenjif.name, nil, false, player)
    end
  end,
})

return fenjif
