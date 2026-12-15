-- General: tj267__zhanghuai (张怀)  Skill: tj267__laoyan (劳燕)
-- original (trigger condition follows tenyear/tenyear_huicui/skills/laoyan.lua)
local laoyan = fk.CreateSkill{
  name = "tj267__laoyan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj267__laoyan"] = "劳燕",
  [":tj267__laoyan"] = "锁定技，其他角色使用牌指定包括你在内多个目标后，你观看牌堆顶X张牌然后展示并获得其中点数不小于此牌的所有牌（X为此牌点数），然后将剩余牌以任意顺序置于牌堆顶。",

  ["#tj267__laoyan-view"] = "劳燕：牌堆顶的牌，其中点数不小于%arg的牌将被你获得",
}

laoyan:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(laoyan.name) and
      data.from ~= player and #data.use.tos > 1 and data.card.number > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.card.number
    local cards = room:getNCards(n)
    if #cards == 0 then return end
    room:viewCards(player, {
      cards = cards,
      skill_name = laoyan.name,
      prompt = "#tj267__laoyan-view:::" .. n,
    })
    local get = table.filter(cards, function(id)
      return Fk:getCardById(id).number >= n
    end)
    if #get > 0 then
      room:showCards(get, player)
      room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, laoyan.name, nil, true, player)
    end
    if player.dead then return end
    local rest = table.filter(cards, function(id)
      return not table.contains(get, id) and table.contains(room.draw_pile, id)
    end)
    if #rest > 1 then
      room:askToGuanxing(player, {
        cards = rest,
        top_limit = { #rest, #rest },
        bottom_limit = { 0, 0 },
        skill_name = laoyan.name,
      })
    end
  end,
})

return laoyan
