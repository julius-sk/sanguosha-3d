local wd__youzhan = fk.CreateSkill {
  name = "wd__youzhan"
}

Fk:loadTranslationTable{
  ['wd__youzhan'] = '诱战',
  ['#wd__youzhan-invoke'] = '诱战：%src 对 %dest 使用%arg，你可以弃置一张装备牌，视为 %dest 使用【诱敌深入】',
  [':wd__youzhan'] = '当以你距离1以内角色为目标的【杀】结算开始时，你可以弃置一张装备牌，视为该角色使用【诱敌深入】。',
}

wd__youzhan:addEffect(fk.PreCardEffect, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wd__youzhan.name) and data.card.trueName == "slash" and player:distanceTo(player.room:getPlayerById(data.to)) <= 1 and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local prompt = ""
    if data.from then
      prompt = "#wd__youzhan-invoke:"..data.from..":"..data.to..":"..data.card:toLogString()
    end
    local card = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = wd__youzhan.name,
      cancelable = true,
      pattern = ".|.|.|.|.|equip",
      prompt = prompt,
      skip = true
    })
    if #card > 0 then
      event:setCostData(skill, card)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(skill), wd__youzhan.name, player, player)
    room:doIndicate(player.id, {data.to})
    local card = Fk:cloneCard("wd_lure_in_deep")
    card.skillName = wd__youzhan.name
    local use = {
      card = card,
      from = data.to,
    }
    use.toCard = data.card
    use.responseToEvent = data
    player.room:useCard(use)
    return true
  end,
})

return wd__youzhan
