-- General: tj255__tengfanglan (滕芳兰)  Skill: tj255__aichen (哀尘)
-- adapted from tenyear/tenyear_huicui/skills/aichen.lua
local aichen = fk.CreateSkill{
  name = "tj255__aichen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj255__aichen"] = "哀尘",
  [":tj255__aichen"] = "锁定技，若牌堆牌数大于80张，你发动“落宠”弃置自己区域内的牌后摸两张牌；若牌堆牌数大于40张，你跳过弃牌阶段；若牌堆牌数小于40张，你的牌无法被响应。",
}

aichen:addEffect(fk.EventPhaseChanging, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(aichen.name) and #player.room.draw_pile > 40 and
      data.phase == Player.Discard and not data.skipped
  end,
  on_use = function(self, event, target, player, data)
    data.skipped = true
  end,
})

aichen:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(aichen.name) and #player.room.draw_pile > 80 then
      for _, move in ipairs(data) do
        if move.skillName == "tj255__luochong" and move.from == player and
          move.moveReason == fk.ReasonDiscard then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, aichen.name)
  end,
})

aichen:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(aichen.name) and #player.room.draw_pile < 40 and
      (data.card.type == Card.TypeBasic or data.card.type == Card.TypeTrick)
  end,
  on_use = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

return aichen
