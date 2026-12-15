
local jihuod = fk.CreateSkill {
  name = "jihuod",
}

Fk:loadTranslationTable{
  ["jihuod"] = "绩惑",
  [":jihuod"] = "每回合限一次，出牌阶段或当你受到伤害后，你可以从游戏外将一张<a href=':qiansiweiyang'>【牵丝未央】</a>"..
  "置于一名其他角色的宝物栏并替换其原装备。",

  ["#jihuod"] = "绩惑：你可以将一张【牵丝未央】置于一名角色的宝物栏（替换其原装备）",
}

local function getJihuodCards(room)
  local cards = room:prepareDeriveCards({
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
    { "qiansiweiyang", Card.Spade, 1 },
  }, jihuod.name)
  cards = table.filter(cards, function (id)
    return room:getCardArea(id) == Card.Void
  end)
  return cards
end

jihuod:addEffect("active", {
  anim_type = "control",
  prompt = "#jihuod",
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(jihuod.name, Player.HistoryTurn) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and
      table.find(getJihuodCards(Fk:currentRoom()), function (id)
        return to_select:canMoveCardIntoEquip(id, true)
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = getJihuodCards(room)[1]
    room:setCardMark(Fk:getCardById(id), MarkEnum.DestructOutEquip, 1)
    room:setCardMark(Fk:getCardById(id), "qiansiweiyang", player.id)
    room:moveCardIntoEquip(target, id, jihuod.name, true, player)
  end,
})

jihuod:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jihuod.name) and
      player:usedSkillTimes(jihuod.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = jihuod.name,
      prompt = "#jihuod",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = getJihuodCards(room)[1]
    room:setCardMark(Fk:getCardById(id), MarkEnum.DestructOutEquip, 1)
    room:setCardMark(Fk:getCardById(id), "qiansiweiyang", player.id)
    room:moveCardIntoEquip(to, id, jihuod.name, true, player)
  end,
})

return jihuod
