-- General: tj264__lvju (吕据)  Skill: tj264__zhengyue (征越)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhengyue.lua (GPL-3.0)
local tj264__zhengyue = fk.CreateSkill {
  name = "tj264__zhengyue",
  derived_piles = "@[tj264__zhengyue]",
}

Fk:loadTranslationTable{
  ["tj264__zhengyue"] = "征越",
  [":tj264__zhengyue"] = "回合开始时，若你的武将牌上没有牌，你可以将牌堆顶的至多五张牌以任意顺序置于你的武将牌上，称为“征”（“征”的数量至多为5）；当你使用牌结算结束后，若此牌与你的第一张“征”花色、点数或牌名相同，则移去此“征”并摸两张牌，否则将此牌置入“征”并可以调整“征”的顺序（当你本回合将第二张牌置入“征”后，你本回合不能再使用牌）。",

  ["@[tj264__zhengyue]"] = "征越",
  ["#tj264__zhengyue-invoke"] = "征越：将牌堆顶至多五张牌置为“征越”牌",

}

---@param player Player
---@param findOne? boolean
---@return integer[]
local getZhengyueCards = function(player, findOne)
  local mark = player:getTableMark("tj264__zhengyue")
  local pile = player:getPile("@[tj264__zhengyue]")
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
    local cards = table.filter(mark, function (id)
      return table.removeOne(pile, id)
    end)
    table.insertTable(cards, pile)
    return cards
  end
end

Fk:addQmlMark{
  name = "tj264__zhengyue",
  how_to_show = function(name, value, p)
    if type(value) ~= "table" then return " " end
    return tostring(#value)
  end,
  qml = function(name, value, p)
    return {
      uri = "LunarLtk.Pages.InfoPopups",
      name = "ViewPile",
      prop = {
        ids = getZhengyueCards(p)
      },
    }
  end,
}

tj264__zhengyue:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj264__zhengyue.name) and #player:getPile("@[tj264__zhengyue]") == 0
  end,
  on_cost = function (self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "1", "2", "3", "4", "5" },
      skill_name = tj264__zhengyue.name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = tonumber(choice) })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local result = room:askToGuanxing(player, {
      cards = room:getNCards(event:getCostData(self).choice),
      bottom_limit = {0, 0},
      skill_name = tj264__zhengyue.name,
      skip = true,
      area_names = {"@[tj264__zhengyue]", ""},
    })
    player:addToPile("@[tj264__zhengyue]", result.top, false, tj264__zhengyue.name, player)
  end,
})

tj264__zhengyue:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj264__zhengyue.name) and #player:getPile("@[tj264__zhengyue]") > 0 then
      local c = Fk:getCardById(getZhengyueCards(player, true)[1])
      if c.number == data.card.number or c:compareSuitWith(data.card) or c.trueName == data.card.trueName then
        return true
      else
        return table.contains({Card.Processing, Card.PlayerJudge, Card.PlayerEquip}, player.room:getCardArea(data.card))
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local c = Fk:getCardById(getZhengyueCards(player, true)[1])
    if c.number == data.card.number or c:compareSuitWith(data.card) or c.trueName == data.card.trueName then
      room:moveCardTo(c, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj264__zhengyue.name, nil, true, player)
      if not player.dead then
        room:setPlayerMark(player, "tj264__zhengyue", getZhengyueCards(player))
        player:drawCards(2, tj264__zhengyue.name)
      end
    else
      local cards = getZhengyueCards(player)
      local to_put = {}
      for _, id in ipairs(Card:getIdList(data.card)) do
        if #cards >= 5 then break end
        table.insert(to_put, id)
        table.insert(cards, id)
      end
      local result = room:askToGuanxing(player, {
        cards = cards,
        bottom_limit = {0, 0},
        skill_name = tj264__zhengyue.name,
        skip = true,
        area_names = {"@[tj264__zhengyue]", ""},
      })
      room:setPlayerMark(player, "tj264__zhengyue", result.top)

      if #to_put > 0 then
        player:addToPile("@[tj264__zhengyue]", to_put, false, tj264__zhengyue.name, player)
        room:addPlayerMark(player, "tj264__zhengyue-turn", #to_put)
      end

    end
  end,
})

tj264__zhengyue:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    -- 用户 2026-12-11 裁定：照新月杀（十周年吕据）的实现，只禁止使用手牌
    if player:getMark("tj264__zhengyue-turn") > 1 then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})

-- AI：总是放满五张“征”：“征”满五张时不匹配的牌不再置入，也就不会触发“本回合不能再使用牌”。
tj264__zhengyue:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "5") then return { "5" }, 1 end
    return { choices[1] }, 0
  end,
})

return tj264__zhengyue
