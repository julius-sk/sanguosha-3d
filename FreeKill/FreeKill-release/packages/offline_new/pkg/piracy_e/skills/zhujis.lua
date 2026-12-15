
local zhujis = fk.CreateSkill {
  name = "ofl_shi__zhujis",
}

Fk:loadTranslationTable{
  ["ofl_shi__zhujis"] = "筑墼",
  [":ofl_shi__zhujis"] = "出牌阶段结束时，你可以弃置任意张花色相同的手牌，然后获得并使用弃牌堆中的一张同花色装备牌。"..
  "若你弃置的牌数不小于你使用此装备前装备区的牌数，你摸两张牌并回复1点体力，且可以发动〖敢决〗。",

  ["#ofl_shi__zhujis-invoke"] = "筑墼：弃置任意张花色相同的手牌，获得并使用弃牌堆中一张该花色的装备牌",
  ["#ofl_shi__zhujis-prey"] = "筑墼：获得并使用一张装备牌",

  ["$ofl_shi__zhujis1"] = "欲阻敌前进，必赖以城甲之坚。",
  ["$ofl_shi__zhujis2"] = "阻敌于外，箭击于内，则无往不胜也。",
  ["$ofl_shi__zhujis3"] = "有此坚垣，敌军何可攻破？",
  ["$ofl_shi__zhujis4"] = "加筑城垣，砺兵缮甲，此战已胜半分。",
}

zhujis:addAuxActiveSkill("#ofl_shi__zhujis", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return table.contains(player:getCardIds("h"), to_select) and
      not player:prohibitDiscard(to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id):compareSuitWith(Fk:getCardById(to_select), true)
      end)
  end,
})

zhujis:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhujis.name) and player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_shi__zhujis",
      prompt = "#ofl_shi__zhujis-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local suit = Fk:getCardById(cards[1]).suit
    local yes = #cards >= #player:getCardIds("e")
    room:throwCard(cards, zhujis.name, player, player)
    if player.dead then return end
    cards = table.filter(room.discard_pile, function (id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeEquip and card.suit == suit and player:canUseTo(card, player)
    end)
    if #cards > 0 then
      local card = room:askToChooseCard(player, {
        target = target,
        flag = { card_data = { { zhujis.name, cards } } },
        skill_name = zhujis.name,
        prompt = "#ofl_shi__zhujis-prey",
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, zhujis.name, nil, true, player)
      if table.contains(player:getCardIds("h"), card) then
        card = Fk:getCardById(card)
        room:useCard{
          from = player,
          tos = { player },
          card = card,
        }
        if player.dead then return end
      end
    end
    if yes then
      player:drawCards(2, zhujis.name)
      if player.dead then return end
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = zhujis.name,
      }
      if player:isNude() then return end
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "ofl_shi__ganjue",
        prompt = "#ofl_shi__ganjue",
      })
      if success and dat then
        local skill = Fk.skills["ofl_shi__ganjue"]
        ---@cast skill ViewAsSkill
        local card = skill:viewAs(player, dat.cards)
        local use = {
          from = player,
          tos = dat.targets,
          card = card,
          extraUse = true,
        }
        skill:beforeUse(player, use)
        room:useCard(use)
      end
    end
  end,
})

return zhujis
