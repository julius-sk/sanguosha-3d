local weiquan = fk.CreateSkill {
  name = "weiquan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["weiquan"] = "威权",
  [":weiquan"] = "限定技，出牌阶段，你可以选择至多X名角色（X为游戏轮数），这些角色依次将一张手牌交给你选择的另一名角色，然后若该角色手牌数"..
  "大于体力值，其执行一个额外的弃牌阶段。",

  ["#weiquan"] = "威权：选择至多%arg名角色，令其交给你指定的角色一张手牌，然后该角色执行一个弃牌阶段",
  ["#weiquan-choose"] = "威权：选择一名角色，所有目标角色交给其一张手牌，然后其执行一个弃牌阶段",
  ["#weiquan-give"] = "威权：请交给 %dest 一张手牌",
}

weiquan:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self)
    return "#weiquan:::"..math.min(Fk:currentRoom():getBanner("RoundCount"), #Fk:currentRoom().alive_players - 1)
  end,
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(weiquan.name, Player.HistoryGame) == 0 and
      Fk:currentRoom():getBanner("RoundCount") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected < math.min(Fk:currentRoom():getBanner("RoundCount"), #Fk:currentRoom().alive_players - 1) and
      not to_select:isKongcheng()
  end,
  feasible = function (self, player, selected, selected_cards, card)
    return #selected > 0 and #selected <= Fk:currentRoom():getBanner("RoundCount") and
      table.find(Fk:currentRoom().alive_players, function (p)
        return not table.contains(selected, p)
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = effect.tos
    room:sortByAction(targets)
    local tos = table.filter(room.alive_players, function (p)
      return not table.contains(targets, p)
    end)
    if #tos == 0 then return end
    local target = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = tos,
      skill_name = weiquan.name,
      prompt = "#weiquan-choose",
      cancelable = false,
      no_indicate = true,
    })[1]
    for _, p in ipairs(targets) do
      if not p:isKongcheng() then
        local card = room:askToCards(p, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = weiquan.name,
          cancelable = false,
          prompt = "#weiquan-give::"..target.id,
        })
        room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonGive, weiquan.name, nil, false, p)
      end
      if target.dead then return end
    end
    if target:getHandcardNum() > target.hp then
      target:gainAnExtraPhase(Player.Discard, weiquan.name, false)
    end
  end,
})

return weiquan
