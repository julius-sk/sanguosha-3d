
local guicai = fk.CreateSkill{
  name = "ty_m__guicai",
}

Fk:loadTranslationTable{
  ["ty_m__guicai"] = "鬼才",
  [":ty_m__guicai"] = "当一名角色的判定牌生效前，你可以打出一张牌代替此判定牌。"..
  "若此牌与被代替的牌颜色不同，则你获得替换前的牌。",

  ["#ty_m__guicai-ask"] = "鬼才：你可以打出一张牌代替 %dest 的“%arg”判定",

  ["$ty_m__guicai1"] = "",
  ["$ty_m__guicai2"] = "",
}

guicai:addEffect(fk.AskForRetrial, {
  guicai = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guicai.name) and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(table.connect(player:getHandlyIds(), player:getCardIds("e")), function (id)
      return not player:prohibitResponse(Fk:getCardById(id))
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = guicai.name,
      include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#ty_m__guicai-ask::"..target.id..":"..data.reason,
      expand_pile = player:getHandlyIds(false),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = data.card
    local new_card = Fk:getCardById(event:getCostData(self).cards[1])
    room:changeJudge{
      card = new_card,
      player = player,
      data = data,
      skillName = guicai.name,
      response = true,
      exchange = card and new_card:compareColorWith(card, true),
    }
  end,
})

return guicai
