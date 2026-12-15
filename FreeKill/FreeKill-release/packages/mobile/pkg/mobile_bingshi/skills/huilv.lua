
local huilv = fk.CreateSkill{
  name = "huilv",
  max_branches_use_time = {
    ["red"] = {
      [Player.HistoryRound] = 1,
    },
    ["black"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["huilv"] = "隳律",
  [":huilv"] = "每轮每种颜色限一次，其他角色的出牌阶段开始时，你可以令其从牌堆中展示并获得一张你指定的颜色的牌，然后此阶段结束时，若："..
  "1.其使用过此牌，你对其造成1点伤害；2.此牌不在弃牌堆，其对你造成1点虚拟伤害，然后你可以将该牌交给另一名角色。",

  ["#huilv-invoke"] = "隳律：你可以令 %dest 获得一张指定颜色的牌，此阶段结束时执行效果",
  ["@huilv-phase"] = "隳律",
  ["#huilv-give"] = "隳律：你可以将%arg交给一名角色",

  ["$huilv1"] = "",
  ["$huilv2"] = "",
}

huilv:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(huilv.name) and target.phase == Player.Play and
      not target.dead and player:usedEffectTimes(self.name, Player.HistoryRound) < 2
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "red", "black" }
    local choices = table.filter(all_choices, function (choice)
      return huilv:withinBranchTimesLimit(player, choice, Player.HistoryRound)
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = huilv.name,
      prompt = "#huilv-invoke::"..target.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, history_branch = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).history_branch
    local card = room:getCardsFromPileByRule(".|.|"..choice)
    if #card > 0 then
      room:showCards(card)
      room:setPlayerMark(player, "huilv-phase", card[1])
      room:setPlayerMark(player, "@huilv-phase", Fk:getCardById(card[1]):toLogString())
      room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonJustMove, huilv.name, nil, true, target)
    end
  end,
})

huilv:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:getMark("huilv-phase") ~= 0 and target.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local id = player:getMark("huilv-phase")
    room:setPlayerMark(player, "huilv-phase", 0)
    if #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      return e.data.from == target and e.data.card.id == id
    end, Player.HistoryTurn) > 0 and
      not target.dead then
      room:doIndicate(player, { target })
      room:damage {
        from = player,
        to = target,
        damage = 1,
        skillName = huilv.name,
      }
      if player.dead then return end
    end
    if room:getCardArea(id) ~= Card.DiscardPile then
      room:doIndicate(target, { player })
      room:damage {
        from = target,
        to = player,
        damage = 1,
        skillName = huilv.name,
        isVirtualDMG = true,
      }
      if player.dead then return end
      if table.contains({
        Card.DrawPile, Card.PlayerHand, Card.PlayerEquip, Card.PlayerJudge
      }, room:getCardArea(id)) then
        local targets = room:getOtherPlayers(target, false)
        if room:getCardArea(id) == Card.PlayerHand then
          table.removeOne(targets, room:getCardOwner(id))
        end
        if #targets == 0 then return end
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = huilv.name,
          prompt = "#huilv-give:::"..Fk:getCardById(id):toLogString(),
          cancelable = true,
        })
        if #to > 0 then
          room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonGive, huilv.name, nil, true, player)
        end
      end
    end
  end,
})

return huilv
