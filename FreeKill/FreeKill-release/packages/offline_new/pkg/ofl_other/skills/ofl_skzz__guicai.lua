
local guicai = fk.CreateSkill{
  name = "ofl_skzz__guicai",
}

Fk:loadTranslationTable{
  ["ofl_skzz__guicai"] = "鬼才",
  [":ofl_skzz__guicai"] = "当一名角色的判定牌生效前，你可以打出一张牌代替判定牌，"..
  "若判定结果点数增加，则你获得原判定牌；若判定结果点数减少，你回复1点体力。",

  ["#ofl_skzz__guicai-ask"] = "鬼才：你可以打出一张牌代替 %dest 的“%arg”判定，若点数增加你获得原判定牌，若点数减少你回复1点体力",

  ["$ofl_skzz__guicai1"] = "万般心思，千般机巧，只为博卿一笑。",
  ["$ofl_skzz__guicai2"] = "命中与卿无缘，我当逆天改命！",
}

guicai:addEffect(fk.AskForRetrial, {
  guicai = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guicai.name) and not player:isNude()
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
      prompt = "#ofl_skzz__guicai-ask::"..target.id..":"..data.reason,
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
    local orig, new = data.card, Fk:getCardById(event:getCostData(self).cards[1])
    room:changeJudge{
      card = new,
      player = player,
      data = data,
      skillName = guicai.name,
      response = true,
      exchange = orig and orig.number < new.number
    }
    if orig and orig.number > new.number and not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = guicai.name,
      }
    end
  end,
})

return guicai
