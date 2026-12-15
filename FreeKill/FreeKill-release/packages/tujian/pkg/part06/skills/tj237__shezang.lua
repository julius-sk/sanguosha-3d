-- General: tj237__zhangxuan (张嫙)  Skill: tj237__shezang (奢葬)
-- adapted from tenyear/tenyear_huicui/skills/shezang.lua
local shezang = fk.CreateSkill{
  name = "tj237__shezang",
}

Fk:loadTranslationTable{
  ["tj237__shezang"] = "奢葬",
  [":tj237__shezang"] = "每回合限一次，当你或你回合内有角色进入濒死状态时，你可以获得牌堆中每种花色的牌各一张。",
}

shezang:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shezang.name) and
      (target == player or player.room.current == player) and
      player:usedSkillTimes(shezang.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { Card.Spade, Card.Club, Card.Heart, Card.Diamond }
    local cards = {}
    for i = #room.draw_pile, 1, -1 do
      local id = room.draw_pile[i]
      if table.removeOne(suits, Fk:getCardById(id).suit) then
        table.insert(cards, id)
      end
    end
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = shezang.name,
        moveVisible = true,
      })
    end
  end,
})

-- 纯收益（从牌堆获得至多四张牌），总是发动
shezang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return shezang
