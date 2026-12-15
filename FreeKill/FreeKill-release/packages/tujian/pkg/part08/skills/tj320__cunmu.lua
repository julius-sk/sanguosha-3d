-- General: 许攸 (tj320__xuyou) / Skill: 寸目 (tj320__cunmu)
-- adapted from shzl/pkg/shadow/skills/cunmu.lua (FreeKill community package, GPL-3.0)
local tj320__cunmu = fk.CreateSkill {
  name = "tj320__cunmu",
  tags = {Skill.Compulsory},
}

Fk:loadTranslationTable{
  ["tj320__cunmu"] = "寸目",
  [":tj320__cunmu"] = "锁定技，当你摸牌时，改为从牌堆底摸牌。",

}

tj320__cunmu:addEffect(fk.BeforeDrawCard, {
  anim_type = "negative",
  on_use = function(self, event, target, player, data)
    data.fromPlace = "bottom"
  end,
})

tj320__cunmu:addTest(function (room, me)
  FkTest.runInRoom(function ()
    room:handleAddLoseSkills(me, tj320__cunmu.name)
  end)
  local card = room:printCard("slash", Card.Spade, 1)
  FkTest.runInRoom(function ()
    room:moveCards({
      ids = {card.id},
      moveReason = fk.ReasonJustMove,
      toArea = Card.DrawPile,
      drawPilePosition = -1,
    })
    me:drawCards(1, tj320__cunmu.name)
  end)
  lu.assertEquals(me:getCardIds(Player.Hand), {card.id})

  local iron_chain = room:printCard("iron_chain", Card.Spade, 1)
  FkTest.setNextReplies(me, {FkTest.ReplyUseSkill("recast", nil, {iron_chain.id})})
  FkTest.runInRoom(function ()
    room:moveCards({
      ids = {card.id},
      moveReason = fk.ReasonJustMove,
      fromArea = Card.PlayerHand,
      from = me,
      toArea = Card.DrawPile,
      drawPilePosition = -1,
    })
    me:gainAnExtraPhase(Player.Play)
  end)
end)

return tj320__cunmu
