
local chaozhen = fk.CreateSkill {
  name = "ofl__chaozhen",
}

Fk:loadTranslationTable{
  ["ofl__chaozhen"] = "朝镇",
  [":ofl__chaozhen"] = "准备阶段或当你进入濒死状态时，你可以摸一张牌并展示，或获得场上点数最小的一张牌，"..
  "若点数不为A，你回复1点体力且此技能本回合失效。",

  ["#ofl__chaozhen-invoke"] = "朝镇：你可以摸一张牌，或从场上获得一张点数最小的牌，若不为A则回复体力",
  ["#ofl__chaozhen-prey"] = "朝镇：从场上获得一张点数最小的牌，若不为A则回复体力",

  ["$ofl__chaozhen1"] = "青锋出鞘，唤起金乌啼，且以剑光洗长天！",
  ["$ofl__chaozhen2"] = "嵩有命，欲投之于渊，如石激水，惊赤螭于长眠。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "draw1", "Field" },
      skill_name = chaozhen.name,
      prompt = "#ofl__chaozhen-invoke"
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards, yes = {}, false
    if event:getCostData(self).choice == "Field" then
      local num = 14
      for _, p in ipairs(room:getAlivePlayers(false)) do
        for _, id in ipairs(p:getCardIds("ej")) do
          if Fk:getCardById(id).number <= num then
            num = Fk:getCardById(id).number
            table.insert(cards, id)
          end
        end
      end
      cards = table.filter(cards, function (id)
        return Fk:getCardById(id).number == num
      end)
      if #cards == 0 then return end
      if #cards > 1 then
        local card_data = {}
        for _, p in ipairs(room:getAlivePlayers()) do
          local ids = table.filter(p:getCardIds("e"), function (id)
            return table.contains(cards, id)
          end)
          if #ids > 0 then
            table.insert(card_data, { p:toLogString(), ids })
          end
          ids = table.filter(p:getCardIds("j"), function (id)
            return table.contains(cards, id)
          end)
          if #ids > 0 then
            table.insert(card_data, { p:toLogString(), ids })
          end
        end
        local id = room:askToChooseCard(player, {
          target = player,
          flag = { card_data = card_data },
          skill_name = chaozhen.name,
          prompt = "#ofl__chaozhen-prey",
        })
        cards = { id }
      end
      yes = Fk:getCardById(cards[1]).number ~= 1
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, chaozhen.name, nil, true, player)
    else
      cards = player:drawCards(1, chaozhen.name)
      if #cards == 0 then return end
      yes = Fk:getCardById(cards[1]).number ~= 1
      cards = table.filter(cards, function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
      if #cards > 0 then
        player:showCards(cards)
      end
    end
    if player.dead then return end
    if yes then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = chaozhen.name,
      }
      room:invalidateSkill(player, chaozhen.name, "-turn")
    end
  end,
}

chaozhen:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chaozhen.name) and player.phase == Player.Start
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

chaozhen:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chaozhen.name) and player.dying
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return chaozhen
