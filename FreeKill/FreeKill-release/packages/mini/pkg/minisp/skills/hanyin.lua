
local hanyin = fk.CreateSkill {
  name = "hanyin",
}

Fk:loadTranslationTable{
  ["hanyin"] = "酣饮",
  [":hanyin"] = "当你使用【酒】结算结束后，你可以移动场上的一张牌，然后因此失去装备区牌的角色摸一张牌。",

  ["#hanyin-move"] = "酣饮：你可以移动场上一张牌，失去装备的角色摸一张牌",

  ["$hanyin1"] = "",
  ["$hanyin2"] = "",
}

hanyin:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hanyin.name) and
      data.card.trueName == "analeptic" and #player.room:canMoveCardInBoard() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = room:askToChooseToMoveCardInBoard(player, {
      skill_name = hanyin.name,
      prompt = "#hanyin-move",
      cancelable = true,
    })
    if #targets > 0 then
      event:setCostData(self, { tos = targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getCostData(self).tos or {}
    local result = room:askToMoveCardInBoard(player, {
      skill_name = hanyin.name,
      target_one = targets[1],
      target_two = targets[2],
    })
    if result == nil or result.from.dead or result.card.type ~= Card.TypeEquip then return end
    result.from:drawCards(1, hanyin.name)
  end,
})

return hanyin
