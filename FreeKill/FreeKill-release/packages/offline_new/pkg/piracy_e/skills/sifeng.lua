
local sifeng = fk.CreateSkill({
  name = "ofl__sifeng",
})

Fk:loadTranslationTable{
  ["ofl__sifeng"] = "伺锋",
  [":ofl__sifeng"] = "结束阶段，你可以摸三张牌，并将一张牌正面朝上置于一名角色的武将牌上，"..
  "其使用牌时，若与你放置的牌颜色不同，你弃置其所有手牌并对其造成1点伤害。"..
  "其回合结束时，你移去此技能放置的牌。",

  ["#ofl__sifeng-give"] = "伺锋：请将一张牌置为一名角色的“伺锋”",

  ["$ofl__sifeng1"] = "某镇卫雍凉，谁敢犯境！",
  ["$ofl__sifeng2"] = "佯败撤兵，诱敌深入，而后合围歼之。",
  ["$ofl__sifeng3"] = "夜不解甲，弓不离手，以防蜀军来攻。",
  ["$ofl__sifeng4"] = "上邽麦熟，急宜先收，勿为蜀军所获。",
  ["$ofl__sifeng5"] = "胜战皆在于势，彼竭我盈，故可克之。",
  ["$ofl__sifeng6"] = "虎豹之骑，摧敌如草芥！",
}

sifeng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sifeng.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, sifeng.name)
    if player:isNude() then return end
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      pattern = ".",
      skill_name = sifeng.name,
      prompt = "#ofl__sifeng-give",
      cancelable = false,
    })
    player:broadcastSkillInvoke(sifeng.name, table.random { 3, 4 })
    to = to[1]
    to:addToPile(sifeng.name, card, true, sifeng.name, player)
    if table.contains(to:getPile(sifeng.name), card[1]) and
      player:hasSkill(sifeng.name, true) then
      room:setCardMark(Fk:getCardById(card[1]), "ofl__sifeng-inarea", player.id)
    end
  end,
})

sifeng:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  audio_index = { 5, 6 },
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(sifeng.name) and
      table.find(target:getPile(sifeng.name), function (id)
        return Fk:getCardById(id):getMark("ofl__sifeng-inarea") == player.id and
          Fk:getCardById(id).color ~= data.card.color
      end)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    target:throwAllCards("h", sifeng.name)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = sifeng.name,
      }
    end
  end,
})

sifeng:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and #player:getPile(sifeng.name) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:moveCardTo(player:getPile(sifeng.name), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, sifeng.name, nil, true, player)
  end,
})

return sifeng
