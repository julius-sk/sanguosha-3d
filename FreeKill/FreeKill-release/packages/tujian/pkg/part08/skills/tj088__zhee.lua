-- General: 郭缇萦 (tj088__guotiying)
-- Skill: 谪厄 (tj088__zhee)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhee.lua

local tj088__zhee = fk.CreateSkill {
  name = "tj088__zhee",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj088__zhee"] = "谪厄",
  [":tj088__zhee"] = "锁定技，游戏开始时，你从牌堆中将【闪电】置入你的判定区；每回合结束时，若弃牌堆中有【闪电】，你将之置于你的判定区。",

}

tj088__zhee:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(tj088__zhee.name) and
      not (
        table.contains(player.sealedSlots, Player.JudgeSlot) or
        player:hasDelayedTrick("lightning")
      )
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local lightning = room:getCardsFromPileByRule("lightning", 1)
    if
      #lightning > 0 and
      not (
        table.contains(player.sealedSlots, Player.JudgeSlot) or
        player:hasDelayedTrick("lightning")
      )
    then
      room:moveCards{
        to = player,
        toArea = Player.Judge,
        ids = lightning,
        moveReason = fk.ReasonPut,
        skillName = tj088__zhee.name,
      }
    end
  end,
})

tj088__zhee:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(tj088__zhee.name) and
      table.find(player.room.discard_pile, function(id) return Fk:getCardById(id).name == "lightning" end) and
      not (
        table.contains(player.sealedSlots, Player.JudgeSlot) or
        player:hasDelayedTrick("lightning")
      )
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local lightning = room:getCardsFromPileByRule("lightning", 1, "discardPile")
    if
      #lightning > 0 and
      not (
        table.contains(player.sealedSlots, Player.JudgeSlot) or
        player:hasDelayedTrick("lightning")
      )
    then
      room:moveCards{
        to = player,
        toArea = Player.Judge,
        ids = lightning,
        moveReason = fk.ReasonPut,
        skillName = tj088__zhee.name,
      }
    end
  end,
})

return tj088__zhee
