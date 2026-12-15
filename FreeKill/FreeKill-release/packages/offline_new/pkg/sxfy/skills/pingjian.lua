local pingjian = fk.CreateSkill {
  name = "sxfy__pingjian",
}

Fk:loadTranslationTable{
  ["sxfy__pingjian"] = "评鉴",
  [":sxfy__pingjian"] = "你可以将一张手牌当“访客”使用，然后你移去一张“访客”。",

  ["#sxfy__pingjian-viewas"] = "评鉴：你可以将一张手牌当“访客”使用，然后你移去一张“访客”",
  ["#sxfy__pingjian-remove"] = "评鉴：请选择移去一张“访客”",
}

pingjian:addEffect("viewas", {
  pattern = ".",
  prompt = "#sxfy__pingjian-viewas",
  interaction = function(self, player)
    local mapper = {}
    local choices = {}
    table.forEach(player:getPile("sxfy__yingmen_fangke"), function(id)
      local name = Fk:getCardById(id).name
      if not mapper[name] then
        mapper[name] = true
        table.insert(choices, name)
      end
    end)

    return UI.CardNameBox { choices = choices }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = pingjian.name
    return card
  end,
  before_use = function(self, player, use)
    use.extra_data = use.extra_data or {}
    use.extra_data.sxfyPingjianUser = player
  end,
  enabled_at_play = function(self, player)
    return #player:getHandlyIds() > 0 and #player:getPile("sxfy__yingmen_fangke") > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getHandlyIds() > 0 and #player:getPile("sxfy__yingmen_fangke") > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return
      #player:getHandlyIds() > 0 and
      not not table.find(player:getPile("sxfy__yingmen_fangke"), function(id)
        return Fk:getCardById(id).trueName == "nullification"
      end)
  end,
})

pingjian:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and (data.extra_data or {}).sxfyPingjianUser == player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #player:getPile("sxfy__yingmen_fangke") > 0 then
      local cards = room:askToCards(
        player,
        {
          skill_name = pingjian.name,
          min_num = 1,
          max_num = 1,
          include_equip = false,
          pattern = ".|.|.|sxfy__yingmen_fangke",
          prompt = "#sxfy__pingjian-remove",
          expand_pile = "sxfy__yingmen_fangke",
          cancelable = false,
        }
      )

      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, pingjian.name, nil, true, player)
    end
  end,
})

return pingjian
