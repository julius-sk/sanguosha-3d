local lvyuan = fk.CreateSkill {
  name = "mini__lvyuan",
}

Fk:loadTranslationTable{
  ["mini__lvyuan"] = "虑远",
  [":mini__lvyuan"] = "每回合限一次，一名角色每回合首次于其摸牌阶段外获得牌后，若其手牌中没有以此法获得的牌，你可以令其从牌堆中获得一张【杀】或【闪】。",

  ["#mini__lvyuan-invoke"] = "虑远：你可以令 %dest 获得一张【杀】或【闪】",
  ["@@mini__lvyuan-inhand"] = "虑远",

  ["$mini__lvyuan1"] = "天下风云多变，皆在肃胸腹之中。",
  ["$mini__lvyuan2"] = "卓识远虑，胜乃可图。",
}

lvyuan:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(lvyuan.name) and player:usedSkillTimes(lvyuan.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.to and move.toArea == Player.Hand and not move.to.dead and move.to.phase ~= Player.Draw and
          move.to:getMark("mini__lvyuan-turn") == 0 then
          player.room:setPlayerMark(move.to, "mini__lvyuan-turn", 1)
          if not table.find(move.to:getCardIds("h"), function (id)
            return Fk:getCardById(id):getMark("@@mini__lvyuan-inhand") > 0
          end) then
            return true
          end
        end
      end
    end
  end,
  on_trigger = function (self, event, target, player, data)
    if player:hasSkill(lvyuan.name) and player:usedSkillTimes(lvyuan.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.to and move.toArea == Player.Hand and not move.to.dead and move.to.phase ~= Player.Draw and
          not table.find(move.to:getCardIds("h"), function (id)
            return Fk:getCardById(id):getMark("@@mini__lvyuan-inhand") > 0
          end) then
          event:setCostData(self, { tos = {move.to} })
          self:doCost(event, target, player, data)
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = room:askToChoice(player, {
      choices = { "slash", "jink", "Cancel" },
      skill_name = lvyuan.name,
      prompt = "#mini__lvyuan-invoke::"..to.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { to }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    local card = room:getCardsFromPileByRule(choice)
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonJustMove, lvyuan.name, nil, false, player, "@@mini__lvyuan-inhand")
    end
  end,
})

return lvyuan
