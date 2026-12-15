
local weizhan = fk.CreateSkill {
  name = "weizhan",
}

Fk:loadTranslationTable{
  ["weizhan"] = "诿战",
  [":weizhan"] = "其他角色的出牌阶段开始时，若你与其距离为1，你可以摸一张牌并交给其至多三张牌，然后本回合结束时，"..
  "若其造成伤害值大于等于X，你摸两张牌；小于X，你获得其区域里的两张牌（X为你交给其牌数）。",

  ["#weizhan-invoke"] = "诿战：你可以摸一张牌并交给 %dest 至多三张牌，根据牌数和其本回合造成的伤害执行效果",
  ["#weizhan-give"] = "诿战：交给 %dest 至多三张牌，根据牌数和其本回合造成的伤害执行效果",
  ["@weizhan-turn"] = "诿战",
  ["#weizhan-prey"] = "诿战：获得 %dest 两张牌",

  ["$weizhan1"] = "",
  ["$weizhan2"] = "",
}

weizhan:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(weizhan.name) and target.phase == Player.Play and
      not target.dead and player:distanceTo(target) == 1
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = weizhan.name,
      prompt = "#weizhan-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, weizhan.name)
    if target.dead then return end
    local cards = {}
    if not player:isNude() then
      cards = room:askToCards(player, {
        min_num = 1,
        max_num = 3,
        include_equip = true,
        prompt = "#weizhan-give::"..target.id,
        skill_name = weizhan.name,
        cancelable = false,
      })
      room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, weizhan.name, nil, false, player)
    end
    if not player.dead and not target.dead then
      room:setPlayerMark(target, "@weizhan-turn", "0/"..#cards)
      room:setPlayerMark(player, "weizhan-turn", { 0, #cards})
    end
  end,
})

weizhan:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@weizhan-turn") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local mark = string.split(player:getMark("@weizhan-turn"), "/")
    mark[1] = tostring(math.floor(tonumber(mark[1]) + data.damage))
    room:setPlayerMark(player, "@weizhan-turn", mark[1].."/"..mark[2])
    for _, p in ipairs(room:getAlivePlayers(false)) do
      if p:getMark("weizhan-turn") ~= 0 then
        mark = p:getTableMark("weizhan-turn")
        mark[1] = mark[1] + data.damage
        room:setPlayerMark(p, "weizhan-turn", mark)
      end
    end
  end,
})

weizhan:addEffect(fk.TurnEnd, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(weizhan.name) and player:getMark("weizhan-turn") ~= 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("weizhan-turn")
    if mark[1] >= mark[2] then
      player:drawCards(2, weizhan.name)
    elseif not target:isNude() then
      local cards = room:askToChooseCards(player, {
        min = 2,
        max = 2,
        target = target,
        flag = "he",
        skill_name = weizhan.name,
        prompt = "#weizhan-prey::"..target.id,
      })
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, weizhan.name, nil, false, player)
    end
  end,
})

return weizhan
