
local jingshi = fk.CreateSkill {
  name = "jingshi",
}

Fk:loadTranslationTable{
  ["jingshi"] = "经世",
  [":jingshi"] = "其他角色回合开始时，其可以根据“魂”的提示猜测并翻开一张扣置的武将牌，若猜对，你摸两张牌并可以交给其两张牌。"..
  "当所有武将牌被翻开后，移去这些牌并再次发动〖著魂〗。",

  ["#jingshi-invoke"] = "经世：你可以猜测 %src 的“著魂”武将，若猜对，其摸两张牌且可以交给你两张牌",
  ["#jingshi_choice"] = "%from 认为 %card 对应 %arg，实则对应 %arg2",
  ["#jingshi-give"] = "经世：你可以交给 %dest 两张牌",
}

jingshi:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(jingshi.name) and
      #player:getPile("zhuhun") > 0 and not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local generals, ids = {}, {}
    for _, id in ipairs(player:getPile("zhuhun")) do
      if Fk:getCardById(id):getMark("zhuhun_shown") == 0 then
        table.insert(generals, Fk:getCardById(id):getMark("zhuhun"))
        table.insert(ids, id)
      end
    end
    table.shuffle(generals)
    local success, dat = room:askToUseActiveSkill(target, {
      skill_name = "#jingshi_active",
      prompt = "#jingshi-invoke:"..player.id,
      cancelable = true,
      extra_data = {
        expand_pile = player:getPile("zhuhun"),
        generals = generals,
      }
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = event:getCostData(self).cards[1]
    local choice = event:getCostData(self).choice
    room:setCardMark(Fk:getCardById(card), "zhuhun_shown", 1)
    room:sendLog{
      type = "#jingshi_choice",
      from = target.id,
      arg = Fk:translate(choice),
      arg2 = Fk:translate(Fk:getCardById(card):getMark("zhuhun")),
      card = { card },
      toast = true,
    }
    if choice == Fk:getCardById(card):getMark("zhuhun") then
      player:drawCards(2, jingshi.name)
      if #player:getCardIds("he") > 1 and not target.dead then
        local cards = room:askToCards(player, {
          min_num = 2,
          max_num = 2,
          include_equip = true,
          skill_name = jingshi.name,
          prompt = "#jingshi-give::"..target.id,
          cancelable = true,
        })
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonGive, jingshi.name, nil, false, player)
        end
      end
    end
    if not player.dead and
      table.every(player:getPile("zhuhun"), function (id)
        return Fk:getCardById(id):getMark("zhuhun_shown") > 0
      end) then
      room:moveCardTo(player:getPile("zhuhun"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, jingshi.name, nil, true, player)
      if not player.dead then
        local skill = Fk.skills["zhuhun"]
        skill:use(event, target, player, {})
      end
    end
  end,
})

return jingshi
