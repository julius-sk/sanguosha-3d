
local mangfu = fk.CreateSkill{
  name = "mangfu",
  related_skills = { "sx__shefu&" }
}

Fk:loadTranslationTable{
  ["mangfu"] = "莽伏",
  [":mangfu"] = "其他角色准备阶段，你可以获得其至多两张手牌并发动等量次〖设伏〗，此回合结束时，你移去你的剩余“伏兵”并失去等量体力。",

  ["#mangfu-invoke"] = "莽伏：你可以获得 %dest 至多两张手牌并发动等量次“设伏”",
  ["#mangfu-prey"] = "莽伏：获得 %dest 至多两张手牌",
}

mangfu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target ~= player and player:hasSkill(mangfu.name) and target.phase == Player.Start and
      not target:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = mangfu.name,
      prompt = "#mangfu-invoke::"..target.id
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToChooseCards(player, {
      target = target,
      min = 1,
      max = 2,
      flag = "h",
      skill_name = mangfu.name,
      prompt = "#mangfu-prey::"..target.id,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, mangfu.name, nil, false, player)
    if player.dead then return end
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    room:handleAddLoseSkills(player, "sx__shefu&", nil, false, true)
    if turn_event then
      turn_event.data.extra_data = turn_event.data.extra_data or {}
      turn_event.data.extra_data.mangfu = turn_event.data.extra_data.mangfu or {}
      turn_event.data.extra_data.mangfu[player] = true
      turn_event:addCleaner(function()
        room:handleAddLoseSkills(player, "-sx__shefu&", nil, false, true)
      end)
    end
    for _ = 1, #cards do
      if player:isKongcheng() then return end
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = "sx__shefu&",
        prompt = "#sx__shefu-put",
        cancelable = false,
      })
      player:addToPile("$sx__shefu", card, false, "sx__shefu&", player)
    end
  end,
})

mangfu:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(mangfu.name) and
      ((data.extra_data or {}).mangfu or {})[player] and
      #player:getPile("$sx__shefu") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = #player:getPile("$sx__shefu")
    room:moveCardTo(player:getPile("$sx__shefu"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, mangfu.name, nil, true, player)
    if not player.dead then
      room:loseHp(player, n, mangfu.name, player)
    end
  end,
})

return mangfu
