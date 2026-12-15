local tuifeng = fk.CreateSkill{
  name = "mini__tuifeng",
  derived_piles = "$mini__tuifeng",
}

Fk:loadTranslationTable{
  ["mini__tuifeng"] = "推锋",
  [":mini__tuifeng"] = "当你受到伤害后，你可以将造成伤害的其中一张牌置于武将牌上，称为“锋”。准备阶段，你获得所有“锋”并摸等量的牌，"..
  "本回合你可以多使用X张【杀】（X为你此次获得的“锋”数）。",

  ["#mini__tuifeng-ask"] = "推锋：你可以将其中一张牌置为“锋”",
  ["$mini__tuifeng"] = "锋",

  ["$mini__tuifeng1"] = "无懈可乘之机，顺手取其旌麾！",
  ["$mini__tuifeng2"] = "此锋为号，推之破敌。",
}

tuifeng:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tuifeng.name) and
      data.card and table.find(Card:getIdList(data.card), function (id)
        return player.room:getCardArea(id) == Card.Processing
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(Card:getIdList(data.card), function (id)
      return room:getCardArea(id) == Card.Processing
    end)
    cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tuifeng.name,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#mini__tuifeng-ask",
      cancelable = true,
      expand_pile = cards,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player:addToPile("$mini__tuifeng", event:getCostData(self).cards, false, tuifeng.name)
  end,
})

tuifeng:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tuifeng.name) and player.phase == Player.Start and
      #player:getPile("$mini__tuifeng") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #player:getPile("$mini__tuifeng")
    room:moveCardTo(player:getPile("$mini__tuifeng"), Card.PlayerHand, player, fk.ReasonJustMove, tuifeng.name, nil, false, player)
    if player.dead then return end
    room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", n)
    player:drawCards(n, tuifeng.name)
  end,
})

return tuifeng
