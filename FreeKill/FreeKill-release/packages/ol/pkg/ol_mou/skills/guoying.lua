
local guoying = fk.CreateSkill{
  name = "guoying",
}

Fk:loadTranslationTable{
  ["guoying"] = "帼英",
  [":guoying"] = "你使用【杀】可以选择任意项：1.此【杀】不计入次数限制；2.此【杀】伤害+1；3.获得目标一张牌。"..
  "然后进行一次判定，若判定结果不是X的倍数（X为你选择的项数），你弃置X张牌，然后获得一张伤害牌。",

  ["#guoying-invoke"] = "帼英：你可以选择任意项，然后进行一次判定",
  ["guoying_times"] = "此【杀】不计次数",
  ["guoying_damage"] = "此【杀】伤害+1",
  ["guoying_prey"] = "获得目标一张牌",
  ["#guoying-prey"] = "帼英：获得 %dest 一张牌",

  ["$guoying1"] = "",
  ["$guoying2"] = "",
}

guoying:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guoying.name) and
      data.card.trueName == "slash"
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      min_num = 1,
      max_num = 3,
      choices = { "guoying_times", "guoying_damage", "guoying_prey" },
      skill_name = guoying.name,
      prompt = "#guoying-invoke",
      cancelable = true,
    })
    if #choices > 0 then
      event:setCostData(self, { choice = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if table.contains(choice, "guoying_times") then
      if not data.extraUse then
        player:addCardUseHistory(data.card.trueName, -1)
        data.extraUse = true
      end
    end
    if table.contains(choice, "guoying_damage") then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if table.contains(choice, "guoying_prey") then
      for _, p in ipairs(data.tos) do
        if not p:isNude() then
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = guoying.name,
            prompt = "#guoying-prey::"..p.id,
          })
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, guoying.name, nil, false, player)
          if player.dead then return end
        end
      end
    end
    local judge = {
      who = player,
      reason = guoying.name,
      pattern = ".",
    }
    room:judge(judge)
    if judge.card and judge.card.number % #choice > 0 and not player.dead then
      room:askToDiscard(player, {
        min_num = #choice,
        max_num = #choice,
        include_equip = true,
        skill_name = guoying.name,
        cancelable = false,
      })
      if player.dead then return end
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).is_damage_card
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, guoying.name, nil, false, player)
      end
    end
  end,
})

return guoying
