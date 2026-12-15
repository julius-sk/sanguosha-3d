-- General: 谋张松 (tj133__mouzhangsong)
-- Skill: 强识 (tj133__qiangshi)
-- original

local qiangshi = fk.CreateSkill {
  name = "tj133__qiangshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj133__qiangshi"] = "强识",
  [":tj133__qiangshi"] = "锁定技，你失去手牌后，你明置一名角色一张手牌，当你使用或打出与本局游戏上一张明置牌花色、点数、类型相同的牌时，你摸一张牌。",

  ["#tj133__qiangshi-choose"] = "强识：选择一名角色，明置其一张手牌",
  ["#tj133__qiangshi-card"] = "强识：明置 %dest 的一张手牌",
  ["@tj133__qiangshi"] = "强识",
  ["@@tj_shown-inhand"] = "明置",
}

local shown_mark = "@@tj_shown-inhand"

qiangshi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(qiangshi.name) then return end
    local lost = false
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            lost = true
            break
          end
        end
      end
      if lost then break end
    end
    return lost and table.find(player.room.alive_players, function(p)
      return table.find(p:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(shown_mark) == 0
      end) ~= nil
    end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return table.find(p:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(shown_mark) == 0
      end) ~= nil
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = qiangshi.name,
      prompt = "#tj133__qiangshi-choose",
      cancelable = false,
    })
    if #to == 0 then to = { targets[1] } end
    event:setCostData(self, { tos = to })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = table.filter(to:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(shown_mark) == 0
    end)
    if #cards == 0 then return end
    local id
    if to == player then
      local chosen = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = qiangshi.name,
        pattern = tostring(Exppattern{ id = cards }),
        prompt = "#tj133__qiangshi-card::"..to.id,
        cancelable = false,
      })
      id = chosen[1]
    else
      id = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { "$Hand", cards } } },
        skill_name = qiangshi.name,
        prompt = "#tj133__qiangshi-card::"..to.id,
      })
    end
    if not id then return end
    local card = Fk:getCardById(id)
    room:setCardMark(card, shown_mark, 1)
    to:showCards({ id })
    -- record the last shown card: suit, number, type
    room:setBanner("tj_last_shown", { card.suit, card.number, card.type })
    room:setPlayerMark(player, "@tj133__qiangshi",
      Fk:translate(card:getSuitString(true)) .. card:getNumberStr() .. " " .. Fk:translate(card:getTypeString()))
  end,
})

local draw_spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(qiangshi.name) then
      local record = player.room:getBanner("tj_last_shown")
      if type(record) ~= "table" then return end
      local card = data.card
      return (card.suit ~= Card.NoSuit and card.suit == record[1]) or
        (card.number > 0 and card.number == record[2]) or card.type == record[3]
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, qiangshi.name)
  end,
}
qiangshi:addEffect(fk.CardUsing, draw_spec)
qiangshi:addEffect(fk.CardResponding, draw_spec)

-- cards carrying the shown mark are visible to everyone
qiangshi:addEffect("visibility", {
  card_visible = function(self, player, card)
    if card:getMark(shown_mark) > 0 then
      return true
    end
  end,
})

return qiangshi
