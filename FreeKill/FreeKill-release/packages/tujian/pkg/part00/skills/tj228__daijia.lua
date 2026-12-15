-- General: 邓晚棠 (tj228__dengwantang)
-- Skill: 黛颊 (tj228__daijia)
-- adapted from tenyear/pkg/tenyear_huicui/skills/daijia.lua (GPL-3.0)
local tj228__daijia = fk.CreateSkill {
  name = "tj228__daijia",
  derived_piles = "tj228__daijia_pile",
}

Fk:loadTranslationTable{
  ["tj228__daijia"] = "黛颊",
  [":tj228__daijia"] = "①每轮开始时，你可回复1点体力，然后随机从牌堆中将5张红色牌置于武将牌上，称为“黛”； ②目标包括你的非延时牌结算后，若你武将牌上有“黛”，你随机获得1张“黛”。",

  ["tj228__daijia_pile"] = "黛",
  ["#tj228__daijia-prey"] = "黛颊：获得一种花色的“黛”",
}

tj228__daijia:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj228__daijia.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj228__daijia.name,
      }
      if player.dead then return end
    end
    local cards = room:getCardsFromPileByRule(".|.|heart,diamond", 5)
    if #cards > 0 then
      player:addToPile("tj228__daijia_pile", cards, true, tj228__daijia.name, player)
    end
  end,
})

tj228__daijia:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj228__daijia.name) and
      data.card.sub_type ~= Card.SubtypeDelayedTrick and
      table.contains(data.tos, player) and #player:getPile("tj228__daijia_pile") > 0
    --实测被【无懈可击】抵消过的锦囊牌不能触发此效果，懒得还原
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(room:tableRandomPick(player:getPile("tj228__daijia_pile")), Card.PlayerHand, player,
      fk.ReasonJustMove, tj228__daijia.name, nil, false, player)
  end,
})

-- AI：回复体力 + 获得“黛”，纯收益
tj228__daijia:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj228__daijia
