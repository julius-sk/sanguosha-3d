
local tianxiang = fk.CreateSkill({
  name = "mini_mou__tianxiang",
})

Fk:loadTranslationTable{
  ["mini_mou__tianxiang"] = "天香",
  [":mini_mou__tianxiang"] = "准备阶段，你移除场上所有“天香”标记并摸X张牌，然后你可以令至多三名其他角色获得“天香”标记"..
  "（X为本次移除的“天香”标记数+2）。<br>"..
  "当你受到伤害时，你可以弃置一张红色手牌并移除一名角色的“天香”标记，若弃置牌的花色为："..
  "<font color='red'>♥</font>，你防止此伤害，然后令其受到防止伤害的来源角色造成的1点伤害；<font color='red'>♦</font>，其交给你两张牌。",

  ["#mini_mou__tianxiang-choose"] = "天香：令至多三名其他角色获得“天香”标记",
  ["@@mini_mou__tianxiang"] = "天香",
  ["#mini_mou__tianxiang-invoke"] = "天香：弃置一张红色手牌并移除一名角色的“天香”标记，根据弃牌花色：<br>"..
  "<font color='red'>♥</font>：令其受伤；<font color='red'>♦</font>，其交给你两张牌",

  ["$mini_mou__tianxiang1"] = "凤眸流盼，美目含情。",
  ["$mini_mou__tianxiang2"] = "灿如春华，皎如秋月。",
}

tianxiang:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianxiang.name) and player.phase == Player.Start
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 2
    for _, p in ipairs(room:getAlivePlayers(false)) do
      if p:getMark("@@mini_mou__tianxiang") > 0 then
        n = n + 1
        room:setPlayerMark(p, "@@mini_mou__tianxiang", 0)
      end
    end
    player:drawCards(n, tianxiang.name)
    if not player:hasSkill(tianxiang.name, true) then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 3,
      targets = room:getOtherPlayers(player, false),
      skill_name = tianxiang.name,
      prompt = "#mini_mou__tianxiang-choose",
      cancelable = true,
    })
    if #tos > 0 then
      for _, p in ipairs(tos) do
        room:setPlayerMark(p, "@@mini_mou__tianxiang", 1)
      end
    end
  end,
})

tianxiang:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianxiang.name) and
      not player:isKongcheng() and
      table.find(player.room:getAlivePlayers(false), function(p)
        return p:getMark("@@mini_mou__tianxiang") > 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function(p)
        return p:getMark("@@mini_mou__tianxiang") > 0
      end)
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = targets,
      pattern = ".|.|red|hand",
      skill_name = tianxiang.name,
      prompt = "#mini_mou__tianxiang-invoke",
      cancelable = true,
      will_throw = true,
    })
    if #to > 0 and #cards == 1 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = event:getCostData(self).cards[1]
    local suit = Fk:getCardById(card).suit
    room:setPlayerMark(to, "@@mini_mou__tianxiang", 0)
    room:throwCard(card, tianxiang.name, player, player)
    if to.dead then return end
    if suit == Card.Heart then
      data:preventDamage()
      room:damage {
        from = data.from,
        to = to,
        damage = 1,
        skillName = tianxiang.name,
      }
    elseif suit == Card.Diamond and not to:isNude() and not player.dead then
      local cards = room:askToCards(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tianxiang.name,
        pattern = to == player and ".|.|.|^hand" or ".",
        prompt = "#mou__tianxiang-give::" .. player.id,
        cancelable = false,
      })
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonGive, tianxiang.name, nil, false, to)
    end
  end,
})

return tianxiang
