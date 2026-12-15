local liexi = fk.CreateSkill {
  name = "os__liexi"
}

Fk:loadTranslationTable{
  ["os__liexi"] = "烈袭",
  [":os__liexi"] = "准备阶段，你可以弃置任意张牌并选择一名其他角色，你对其造成1点伤害，若你弃置的牌数小于其体力值，" ..
  "其对你造成1点伤害；若你弃置的牌中包含装备牌，你对其造成1点伤害。然后你从牌堆中获得X张类型不相同的牌（X为你弃置牌的类型数）。",

  ["#os__liexi-invoke"] = "烈袭：弃置任意张牌并选择一名其他角色，对其造成1点伤害",

  ["$os__liexi1"] = "短兵强击，贯汝心扉！",
  ["$os__liexi2"] = "性刚情烈，目不容奸！"
}

liexi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(liexi.name) and player.phase == Player.Start and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    ---@type string
    local skillName = liexi.name
    local room = player.room
    local to, cids = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = #player:getCardIds("he"),
      targets = room:getOtherPlayers(player, false),
      include_equip = true,
      skill_name = skillName,
      cancelable = true,
      skip = true,
      prompt = "#os__liexi-invoke",
      will_throw = true,
    })
    if #to > 0 and #cids > 0 then
      event:setCostData(self, {tos = to, cards = cids})
      return true
    end
    return false
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = liexi.name
    local room = player.room
    local cards = event:getCostData(self).cards ---@cast cards -nil
    local to = event:getCostData(self).tos[1]
    local yes = false
    local types = {}
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      local type = card.type
      table.insertIfNeed(types, type)
      if not yes and type == Card.TypeEquip then
        yes = true
      end
    end
    room:throwCard(cards, skillName, player, player)
    if to.dead then return end
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = skillName,
    }
    if to.dead then return end
    if #cards < to.hp and not player.dead then
      room:damage{
        from = to,
        to = player,
        damage = 1,
        skillName = skillName,
      }
    end
    if yes and not to.dead then
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = skillName,
      }
    end
    if player.dead then return end
    local card_types = room:tableRandomPick({"basic", "trick", "equip"}, #types)
    cards = {}
    for _, t in ipairs(card_types) do
      local cardIds = room:getCardsFromPileByRule(".|.|.|.|.|" .. t)
      if #cardIds > 0 then
        table.insertTable(cards, cardIds)
      end
    end
    if #cards > 0 then
      room:obtainCard(player, cards, false, fk.ReasonPrey, player, liexi.name)
    end
  end,
})

return liexi
