local mouHuoshou = fk.CreateSkill({
  name = "mini_mou__huoshou",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__huoshou"] = "祸首",
  [":mini_mou__huoshou"] = "锁定技，【南蛮入侵】对你无效；"..
  "当其他角色使用【南蛮入侵】指定目标后，你代替其成为此牌造成的伤害的来源；"..
  "出牌阶段开始时，你令一名角色本回合不可响应【南蛮入侵】，然后你选择一项："..
  "1.将手牌中所有【杀】和【闪】当作一张【南蛮入侵】使用。"..
  "2.获得弃牌堆中一张【南蛮入侵】。",

  ["#mini_mou__huoshou-target"] = "祸首：选择一名角色，令其本回合不可响应【南蛮入侵】",
  ["@@mini_mou__huoshou-turn"] = "祸首",
  ["mini_mou__huoshou_get"] = "获得弃牌堆中一张【南蛮入侵】",
  ["mini_mou__huoshou_use"] = "将手牌中所有【杀】和【闪】当作一张【南蛮入侵】使用",

  ["$mini_mou__huoshou1"] = "祸由我扛，夫人只管纵刃杀敌！",
  ["$mini_mou__huoshou2"] = "想赢？先过我们这一关。",
}

mouHuoshou:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player == data.to and player:hasSkill(mouHuoshou.name) and data.card.trueName == "savage_assault"
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

mouHuoshou:addEffect(fk.TargetSpecified, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and data.firstTarget and player:hasSkill(mouHuoshou.name) and data.card.trueName == "savage_assault"
  end,
  on_use = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.mini_mou__huoshou = player.id
  end,
})

mouHuoshou:addEffect(fk.PreDamage, {
  can_refresh = function(self, event, target, player, data)
    if data.card and data.card.trueName == "savage_assault" then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if e then
        local use = e.data
        return use.extra_data and use.extra_data.mini_mou__huoshou
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if e then
      local use = e.data
      data.from = room:getPlayerById(use.extra_data.mini_mou__huoshou)
    end
  end,
})

mouHuoshou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player == target and player:hasSkill(mouHuoshou.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      skill_name = mouHuoshou.name,
      min_num = 1,
      max_num = 1,
      prompt = "#mini_mou__huoshou-target",
      cancelable = false,
    })
    event:setCostData(self, { tos = to })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@mini_mou__huoshou-turn", 1)
    local cards = table.filter(player:getCardIds("h"), function(c)
      return table.contains({"jink", "slash"}, Fk:getCardById(c).trueName)
    end)
    local choices = {"mini_mou__huoshou_get"}
    if #cards > 0 then
      table.insert(choices, 1, "mini_mou__huoshou_use")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = mouHuoshou.name,
    })
    if choice == "mini_mou__huoshou_use" then
      room:useVirtualCard("savage_assault", cards, player, room:getOtherPlayers(player), mouHuoshou.name, true)
    else
      cards = room:getCardsFromPileByRule("savage_assault", 1, "discardPile")
      if #cards > 0 then
        room:obtainCard(player, cards, true, fk.ReasonPrey, player, mouHuoshou.name)
      end
    end
  end,
})

mouHuoshou:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "savage_assault"
  end,
  on_refresh = function (self, event, target, player, data)
    for _, p in ipairs(data.tos) do
      if p:getMark("@@mini_mou__huoshou-turn") > 0 then
        data:setDisresponsive(p)
      end
    end
  end,
})

return mouHuoshou
