local shelie = fk.CreateSkill {
  name = "ofl__shelie",
}

Fk:loadTranslationTable{
  ["ofl__shelie"] = "涉猎",
  [":ofl__shelie"] = "摸牌阶段，你可以改为亮出牌堆顶的五张牌，然后获得其中每种花色的牌各一张。"..
  "当你造成伤害时，你可以发动一次〖涉猎〗。",

  ["$ofl__shelie1"] = "从主之劝，博览群书。",
  ["$ofl__shelie2"] = "为将者，自当识天晓地。",
}

local spec = {
  on_use = function(self, event, target, player, data)
    data.phase_end = true
    local room = player.room
    local cards = room:getNCards(5)
    room:turnOverCardsFromDrawPile(player, cards, shelie.name)
    local get = {}
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      if table.every(get, function (id2)
        return Fk:getCardById(id2).suit ~= suit
      end) then
        table.insert(get, id)
      end
    end
    get = room:askToArrangeCards(player, {
      skill_name = shelie.name,
      card_map = cards,
      prompt = "#shelie-choose",
      free_arrange = false,
      box_size = 0,
      max_limit = { 5, 4 },
      min_limit = { 0, #get },
      poxi_type = "shelie",
      default_choice = {{}, get},
    })[2]
    if #get > 0 then
      room:obtainCard(player, get, true, fk.ReasonJustMove, player, shelie.name)
    end
    room:cleanProcessingArea(cards)
  end,
}

shelie:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shelie.name) and player.phase == Player.Draw and
      not data.phase_end
  end,
  on_use = spec.on_use,
})

shelie:addEffect(fk.DamageCaused, {
  anim_type = "drawcard",
  on_use = spec.on_use,
})

return shelie
