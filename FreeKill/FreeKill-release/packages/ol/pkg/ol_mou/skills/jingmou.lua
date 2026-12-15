
local jingmou = fk.CreateSkill {
  name = "ol__jingmou",
}

Fk:loadTranslationTable{
  ["ol__jingmou"] = "靖谋",
  [":ol__jingmou"] = "准备阶段或当你受到1点伤害后，你可以获得一张普通锦囊牌，然后此回合结束时，你可以选择一项："..
  "1.将这些牌当一张本回合被使用过的锦囊牌使用；2.变更势力至蜀，获得〖破阵〗，失去〖靖谋〗。",

  ["@@ol__jingmou-inhand-turn"] = "靖谋",
  ["#ol__jingmou-choice"] = "靖谋：你可以选择一项",
  ["ol__jingmou_use"] = "将所有“靖谋”牌当一张锦囊牌使用",
  ["ol__jingmou_change"] = "变更势力至蜀，获得“破阵”，失去“靖谋”",
  ["#ol__jingmou-use"] = "靖谋：将所有“靖谋”牌当一张锦囊牌使用",

  ["$ol__jingmou1"] = "",
  ["$ol__jingmou2"] = "",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, id in ipairs(room.draw_pile) do
      if Fk:getCardById(id):isCommonTrick() then
        table.insert(cards, id)
      end
    end
    room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, jingmou.name, nil, false, player,
      "@@ol__jingmou-inhand-turn")
  end,
}

jingmou:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jingmou.name) and player.phase == Player.Start
  end,
  on_use = spec.on_use,
})

jingmou:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = spec.on_use,
})

jingmou:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jingmou.name) and player:usedSkillTimes(jingmou.name, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local all_names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.card.type == Card.TypeTrick then
        table.insertIfNeed(all_names, e.data.card.name)
      end
    end, Player.HistoryTurn)
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@ol__jingmou-inhand-turn") > 0
    end)
    local names = player:getViewAsCardNames("ol__jingmou", all_names, cards)
    local choices = { "ol__jingmou_change" }
    if #cards > 0 and #names > 0 then
      table.insert(choices, 1, "ol__jingmou_use")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "ol__jingmou_use", "ol__jingmou_change" },
      skill_name = jingmou.name,
      prompt = "#ol__jingmou-choice",
      cancelable = true,
    })
    if choice == "ol__jingmou_use" then
      local use = room:askToUseVirtualCard(player, {
        name = all_names,
        skill_name = jingmou.name,
        prompt = "#ol__jingmou-use",
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
        subcards = cards,
        skip = true,
      })
      if use then
        event:setCostData(self, { choice = "ol__jingmou_use", extra_data = use })
        return true
      end
    elseif choice == "ol__jingmou_change" then
      event:setCostData(self, { choice = "ol__jingmou_change" })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "ol__jingmou_change" then
      room:changeKingdom(player, "shu", true)
      room:handleAddLoseSkills(player, "ol__pozhen|-ol__jingmou")
    else
      room:useCard(event:getCostData(self).extra_data)
    end
  end,
})

local AI = Fk.Ltk.AI
jingmou:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return jingmou
