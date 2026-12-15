
local jiangchi = fk.CreateSkill {
  name = "wzzz__jiangchi",
}

Fk:loadTranslationTable{
  ["wzzz__jiangchi"] = "将驰",
  [":wzzz__jiangchi"] = "出牌阶段开始时，你可以选择一项：<br>"..
  "1.摸两张牌，本阶段不能使用或打出【杀】，弃牌阶段开始时，你可以展示任意张【杀】并令这些牌此阶段不计入手牌上限；<br>"..
  "2.摸一张牌；<br>3.弃置一张牌，此阶段使用【杀】无距离限制且可以多使用一张【杀】。",

  ["#wzzz__jiangchi-show"] = "将驰：你可以展示任意张【杀】，令这些牌本阶段不计入手牌上限",

  ["$wzzz__jiangchi1"] = "屯粮坚守，待敌纰漏。",
  ["$wzzz__jiangchi2"] = "身当矢石，驰骛四方。",
}

jiangchi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiangchi.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "ty_ex__jiangchi_active",
      prompt = "#ty_ex__jiangchi-invoke",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "wzzz__jiangchi_discard" then
      room:setPlayerMark(player, "@@wzzz__jiangchi_targetmod-phase", 1)
      room:throwCard(event:getCostData(self).cards, jiangchi.name, player, player)
    elseif choice == "draw1" then
      player:drawCards(1, jiangchi.name)
    elseif choice == "wzzz__jiangchi_draw2" then
      room:setPlayerMark(player, "@@wzzz__jiangchi_prohibit-phase", 1)
      room:setPlayerMark(player, "wzzz__jiangchi_discard-turn", 1)
      player:drawCards(2, jiangchi.name)
    end
  end,
})

jiangchi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiangchi.name) and player.phase == Player.Discard and
      not player:isKongcheng() and player:getMark("wzzz__jiangchi_discard-turn") > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = false,
      skill_name = jiangchi.name,
      pattern = "slash",
      prompt = "#wzzz__jiangchi-show",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    player:showCards(cards)
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards > 0 then
      for _, id in ipairs(cards) do
        room:setCardMark(Fk:getCardById(id), "wzzz__jiangchi-inhand-phase", 1)
      end
    end
  end,
})

jiangchi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if card and card.trueName == "slash" and player:getMark("@@wzzz__jiangchi_targetmod-phase") > 0 and
      scope == Player.HistoryPhase then
      return 1
    end
  end,
  bypass_distances = function(self, player, skill, card, to)
    return skill.trueName == "slash_skill" and player:getMark("@@wzzz__jiangchi_targetmod-phase") > 0
  end,
})

jiangchi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("@@wzzz__jiangchi_prohibit-phase") > 0 and card and card.trueName == "slash"
  end,
  prohibit_response = function (self, player, card)
    return player:getMark("@@wzzz__jiangchi_prohibit-phase") > 0 and card and card.trueName == "slash"
  end
})

jiangchi:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("wzzz__jiangchi-inhand-phase") > 0
  end,
})

return jiangchi
