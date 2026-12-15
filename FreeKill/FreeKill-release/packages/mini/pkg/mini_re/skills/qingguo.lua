
local qingguo = fk.CreateSkill {
  name = "mini_mou__qingguo",
}

Fk:loadTranslationTable{
  ["mini_mou__qingguo"] = "倾国",
  [":mini_mou__qingguo"] = "你可以将一张黑色手牌当【闪】使用或打出。<br>"..
  "攻击范围内包含你的角色回合开始时，你可以令其无法使用或打出本回合获得的非伤害牌，直到其使用伤害牌指定你为目标后或本回合结束。",

  ["#mini_mou__qingguo"] = "倾国：你可以将一张黑色手牌当【闪】使用或打出",
  ["#mini_mou__qingguo-invoke"] = "倾国：你可以令 %dest 无法使用打出本回合获得的非伤害牌",
  ["@@mini_mou__qingguo-turn"] = "倾国禁用牌",
  ["@@mini_mou__qingguo-inhand-turn"] = "倾国",

  ["$mini_mou__qingguo1"] = "",
  ["$mini_mou__qingguo2"] = "",
}

qingguo:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "jink",
  prompt = "#mini_mou__qingguo",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("jink")
    c.skillName = qingguo.name
    c:addSubcard(cards[1])
    return c
  end,
})

qingguo:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target:inMyAttackRange(player) and player:hasSkill(qingguo.name)
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = qingguo.name,
      prompt = "#mini_mou__qingguo-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addTableMark(target, "@@mini_mou__qingguo-turn", player)
  end,
})

qingguo:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("@@mini_mou__qingguo-turn") ~= 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) and
            not info.beforeCard.is_damage_card then
            room:setCardMark(Fk:getCardById(info.cardId), "@@mini_mou__qingguo-inhand-turn", 1)
          end
        end
      end
    end
  end,
})

qingguo:addEffect(fk.TargetSpecified, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.is_damage_card and
      player:getMark("@@mini_mou__qingguo-turn") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removeTableMark(player, "@@mini_mou__qingguo-turn", data.to)
    if player:getMark("@@mini_mou__qingguo-turn") == 0 then
      room:clearHandMark(player, "@@mini_mou__qingguo-inhand-turn")
    end
  end,
})

qingguo:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return card:getMark("@@mini_mou__qingguo-inhand-turn") > 0
  end,
  prohibit_response = function (self, player, card)
    return card:getMark("@@mini_mou__qingguo-inhand-turn") > 0
  end,
})

return qingguo
