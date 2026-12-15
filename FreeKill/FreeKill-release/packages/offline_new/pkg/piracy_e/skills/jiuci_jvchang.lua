
local jvchang = fk.CreateSkill {
  name = "ofl__weisi_jvchang&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_jvchang&"] = "秬鬯",
  [":ofl__weisi_jvchang&"] = "当你的判定牌生效前，你可以打出一张牌代替之。",

  ["#ofl__weisi_jvchang-ask"] = "秬鬯：你可以打出一张牌代替你的“%arg”判定",
}

jvchang:addEffect(fk.AskForRetrial, {
  jvchang = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@[ofl__weisi]"), jvchang.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(table.connect(player:getHandlyIds(), player:getCardIds("e")), function (id)
      return not player:prohibitResponse(Fk:getCardById(id))
    end)
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = jvchang.name,
      include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#ofl__weisi_jvchang-ask:::"..data.reason,
      expand_pile = player:getHandlyIds(false),
      cancelable = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeJudge{
      card = Fk:getCardById(event:getCostData(self).cards[1]),
      player = player,
      data = data,
      skillName = jvchang.name,
      response = true,
    }
  end,
})

return jvchang
