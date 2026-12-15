local yance = fk.CreateSkill {
  name = "cqym__yance",
  derived_piles = "@[cqym__yance]",
}

Fk:loadTranslationTable {
  ["cqym__yance"] = "演策",
  [":cqym__yance"] = "每轮开始时，你可以摸五张牌并将等量张手牌以任意顺序扣置于武将牌上直到本轮结束。" ..
      "当一张牌被使用时，你移去武将牌上的首张牌，每满足一项便摸一张牌：1.两者花色相同；2.两者类别相同。",

  ["@[cqym__yance]"] = "演策",
  ["#cqym__yance-ask"] = "演策：将%arg张手牌以任意顺序扣置",

  ["$cqym__yance1"] = "只恨百密一疏，未可一网打尽。",
  ["$cqym__yance2"] = "竟然如此棘手，此人当为劲敌。",
  ["$cqym__yance3"] = "尽料敌计，使其无计可施。",
  ["$cqym__yance4"] = "但有此策在手，天下局势已明。",
  ["$cqym__yance5"] = "竟然无一应验，果真天意如此？",
  ["$cqym__yance6"] = "欲知敌计何出，待吾演策一二。",
  ["$cqym__yance7"] = "对敌尤要静心，行策还需细谋。",
}

---@param player Player
---@param findOne? boolean
---@return integer[]
local getYanceCards = function(player, findOne)
  local mark = player:getTableMark(yance.name)
  local pile = player:getPile("@[cqym__yance]")
  if #pile == 0 then
    return {}
  end
  if findOne then
    for _, id in ipairs(mark) do
      if table.contains(pile, id) then
        return { id }
      end
    end
    return { pile[1] }
  else
    local cards = table.filter(mark, function(id)
      return table.removeOne(pile, id)
    end)
    table.insertTable(cards, pile)
    return cards
  end
end

Fk:addQmlMark {
  name = yance.name,
  how_to_show = function(name, value, p)
    if type(value) ~= "table" then return " " end
    return tostring(#value)
  end,
  qml = function(name, value, p)
    if Self:isBuddy(p) or p:getMark("cqym__fangqiu-round") > 0 then
      return {
        uri = "LunarLtk.Pages.InfoPopups",
        name = "ViewPile",
        prop = {
          ids = getYanceCards(p)
        },
      }
    end
  end,
}

yance:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  audio_index = { 6, 7 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yance.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(5, yance.name)
    if player:isKongcheng() then return end
    local n = math.min(5, player:getHandcardNum())
    local result = room:askToArrangeCards(player, {
      skill_name = yance.name,
      card_map = {
        {}, player:getCardIds("h"),
        yance.name, "$Hand",
      },
      max_limit = { n, player:getHandcardNum() },
      min_limit = { n, 0 },
      prompt = "#cqym__yance-ask:::" .. n,
      free_arrange = true,
    })
    player:addToPile("@[cqym__yance]", result[1], false, yance.name, player)
  end,
})

yance:addEffect(fk.RoundEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yance.name) and #player:getPile("@[cqym__yance]") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile("@[cqym__yance]"), Card.PlayerHand, player, fk.ReasonJustMove, yance.name, nil,
      false, player)
  end,
})

yance:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yance.name) and #player:getPile("@[cqym__yance]") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(getYanceCards(player, true)[1])
    local n = 0
    if card:compareSuitWith(data.card) then
      n = n + 1
    end
    if card.type == data.card.type then
      n = n + 1
    end
    room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, yance.name, nil, true, player)
    if not player.dead then
      if n > 0 then
        room:notifySkillInvoked(player, yance.name, "drawcard")
        if n == 1 then
          player:broadcastSkillInvoke(yance.name, table.random { 1, 2 })
        else
          player:broadcastSkillInvoke(yance.name, table.random { 3, 4 })
        end
        if player:getMark("cqym__fangqiu-round") > 0 then
          n = n * 2
        end
        player:drawCards(n, yance.name)
      else
        room:notifySkillInvoked(player, yance.name, "negative")
        player:broadcastSkillInvoke(yance.name, 5)
      end
    end
  end,
})

yance:addEffect("visibility", {
  move_visible = function(self, player, info, move)
    if move.specialName == "@[cqym__yance]" then
      return false
    end
  end
})

return yance
