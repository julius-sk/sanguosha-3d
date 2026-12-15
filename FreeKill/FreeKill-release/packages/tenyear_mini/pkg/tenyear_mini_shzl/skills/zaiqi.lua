
local zaiqi = fk.CreateSkill {
  name = "ty_m__zaiqi",
}

Fk:loadTranslationTable{
  ["ty_m__zaiqi"] = "再起",
  [":ty_m__zaiqi"] = "摸牌阶段开始时，亮出牌堆顶X+1张牌，你将其中的<font color='red'>♥</font>牌置入弃牌堆并回复等量体力，"..
  "获得其余的非<font color='red'>♥</font>牌（X为你已损失体力值）。",

  ["$ty_m__zaiqi1"] = "",
  ["$ty_m__zaiqi2"] = "",
}

zaiqi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zaiqi.name) and player.phase == Player.Draw and not data.phase_end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getLostHp() + 1
    local cards = room:getNCards(n)
    room:turnOverCardsFromDrawPile(player, cards, zaiqi.name)
    room:delay(2000)
    local hearts, to_get = {}, {}
    for _, id in ipairs(cards) do
      if Fk:getCardById(id).suit == Card.Heart then
        table.insert(hearts, id)
      else
        table.insert(to_get, id)
      end
    end
    if #hearts > 0 then
      room:recover{
        who = player,
        num = #hearts,
        recoverBy = player,
        skillName = zaiqi.name,
      }
      room:cleanProcessingArea(hearts)
    end
    if #to_get > 0 and not player.dead then
      room:obtainCard(player, to_get, true, fk.ReasonJustMove, player, zaiqi.name)
    end
    room:cleanProcessingArea(cards)
  end,
})

return zaiqi
