
local shuangxiong = fk.CreateSkill{
  name = "ty_m__shuangxiong",
}

Fk:loadTranslationTable {
  ["ty_m__shuangxiong"] = "双雄",
  [":ty_m__shuangxiong"] = "出牌阶段开始时，你可以摸一张牌并展示一张手牌，然后此回合你可以将一张与此牌不同颜色的手牌当【决斗】使用；"..
  "当你受到以此法使用的【决斗】的伤害后，你可以获得其他角色响应此【决斗】打出的【杀】。",

  ["@ty_m__shuangxiong-turn"] = "双雄",
  ["#ty_m__shuangxiong-invoke"] = "双雄：你可以摸一张牌并展示一张手牌，本回合可以将不同颜色的手牌当【决斗】使用",
  ["#ty_m__shuangxiong-show"] = "双雄：展示一张手牌，本回合可以将不同颜色的手牌当【决斗】使用",
  ["#ty_m__shuangxiong"] = "双雄：你可以将一张%arg牌当【决斗】使用",

  ["$ty_m__shuangxiong1"] = "",
  ["$ty_m__shuangxiong2"] = "",
}

shuangxiong:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "duel",
  prompt = function(self, player)
    local mark = player:getTableMark("@ty_m__shuangxiong-turn")
    local color = ""
    if #mark == 1 then
      if mark[1] == "red" then
        color = "black"
      else
        color = "red"
      end
    end
    return "#ty_m__shuangxiong:::"..color
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name, selected)
    local colors = player:getTableMark("@ty_m__shuangxiong-turn")
    if #colors > 0 then
      local _colors = {}
      if table.contains(colors, "red") then
        table.insert(_colors, "black")
      end
      if table.contains(colors, "black") then
        table.insert(_colors, "red")
      end
      return {
        max_num = 1,
        min_num = 1,
        pattern = ".|.|" .. table.concat(_colors, ","),
      }
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("duel")
    c.skillName = shuangxiong.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("@ty_m__shuangxiong-turn") > 0
  end,
  enabled_at_response = function(self, player, response)
    return #player:getTableMark("@ty_m__shuangxiong-turn") > 0 and not response
  end,
})

shuangxiong:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shuangxiong.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shuangxiong.name,
      prompt = "#ty_m__shuangxiong-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, shuangxiong.name)
    if player:isKongcheng() then return end
    local id = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = shuangxiong.name,
      cancelable = false,
      prompt = "#ty_m__shuangxiong-show",
    })[1]
    local color = Fk:getCardById(id):getColorString()
    room:addTableMarkIfNeed(player, "@ty_m__shuangxiong-turn", color)
    player:showCards(id, player)
  end,
})

shuangxiong:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(shuangxiong.name) or player.phase ~= Player.Finish then return end
    local room = player.room
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
    if turn_event == nil then return false end
    local cards = {}
    local damage
    room.logic:getActualDamageEvents(1, function(e)
      damage = e.data
      if damage.to == player and damage.card then
        table.insertTableIfNeed(cards, Card:getIdList(damage.card))
      end
    end, nil, turn_event.id)
    cards = table.filter(cards, function (id)
      return room:getCardArea(id) == Card.DiscardPile
    end)
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, event:getCostData(self).cards, true, fk.ReasonJustMove, player, shuangxiong.name)
  end,
})

shuangxiong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shuangxiong.name) and
      data.card and table.contains(data.card.skillNames, shuangxiong.name) then
      local room = player.room
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event == nil then return end
      local cards = {}
      room.logic:getEventsByRule(GameEvent.RespondCard, 1, function (e)
        local response = e.data
        if response.responseToEvent and response.responseToEvent.card and
          table.contains(response.responseToEvent.card.skillNames, shuangxiong.name) and
          response.responseToEvent.from == player and
          response.from ~= player then
          local ids = response.card:isVirtual() and response.card.subcards or { response.card.id }
          for _, id in ipairs(ids) do
            if room:getCardArea(id) == Card.DiscardPile then
              table.insertIfNeed(cards, id)
            end
          end
        end
      end, use_event.id)
      if #cards > 0 then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shuangxiong.name,
      prompt = "#m_ex__shuangxiong-prey",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonJustMove, shuangxiong.name, nil, true, player)
  end,
})

return shuangxiong