local wd__duoqi = fk.CreateSkill {
  name = "wd__duoqi"
}

Fk:loadTranslationTable{
  ['wd__duoqi'] = '夺气',
  ['liufu_zhu'] = '筑',
  ['#wd__duoqi-invoke'] = '夺气：你可以将一张“筑”置入弃牌堆，终止一切结算并令 %dest 的出牌阶段立即结束',
  [':wd__duoqi'] = '当其他角色的出牌阶段内牌被弃置时，你可以将一张“筑”置入弃牌堆，在事件结算完成后结束该出牌阶段。',
}

wd__duoqi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  expand_pile = "liufu_zhu",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wd__duoqi.name) and #player:getPile("liufu_zhu") > 0 and player.room.current and player.room.current.phase == Player.Play then
      for _, move in ipairs(data) do
        if move.moveReason == fk.ReasonDiscard then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      pattern = ".|.|.|liufu_zhu|.|.",
      prompt = "#wd__duoqi-invoke::" .. player.room.current.id,
      skill_name = "liufu_zhu",
    })
    if #card > 0 then
      event:setCostData(self, card)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCards({
      from = player.id,
      ids = event:getCostData(self),
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonPutIntoDiscardPile,
      skillName = wd__duoqi.name,
      specialName = "liufu_zhu",
    })
    room.logic:getCurrentEvent():findParent(GameEvent.Phase):shutdown()
  end,
})

return wd__duoqi
