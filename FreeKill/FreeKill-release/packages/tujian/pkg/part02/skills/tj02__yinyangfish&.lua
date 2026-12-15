-- Shared helper skill of part02: the 阴阳鱼 mark (used by tj129__qiaozong and tj199__polu).
-- adapted from hegemony/pkg/gamemodes/skills/yinyangfish.lua (FreeKill community package, GPL-3.0)
-- Give a fish with:
--   room:addPlayerMark(p, "@tj02__yinyangfish", 1)
--   room:handleAddLoseSkills(p, "tj02__yinyangfish&", nil, false, true)
local yinyangfish = fk.CreateSkill{
  name = "tj02__yinyangfish&",
}

Fk:loadTranslationTable{
  ["tj02__yinyangfish&"] = "阴阳鱼",
  [":tj02__yinyangfish&"] = "出牌阶段，你可以弃一枚“阴阳鱼”，摸一张牌；弃牌阶段开始时，你可以弃一枚“阴阳鱼”，此回合手牌上限+2。",
  ["#tj02__yinyangfish"] = "你可以弃一枚“阴阳鱼”，摸一张牌",
  ["#tj02__yinyangfish-max"] = "你可以弃一枚“阴阳鱼”，此回合手牌上限+2",
  ["@tj02__yinyangfish"] = "阴阳鱼",
}

yinyangfish:addEffect("active", {
  prompt = "#tj02__yinyangfish",
  anim_type = "drawcard",
  can_use = function(self, player)
    return player:getMark("@tj02__yinyangfish") > 0
  end,
  card_filter = Util.FalseFunc,
  card_num = 0,
  target_num = 0,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@tj02__yinyangfish", 1)
    player:drawCards(1, yinyangfish.name)
  end,
})

yinyangfish:addEffect(fk.EventPhaseStart, {
  priority = 0.1,
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Discard
      and player:hasSkill(yinyangfish.name)
      and player:getMark("@tj02__yinyangfish") > 0
      and player:getHandcardNum() > player:getMaxCards()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yinyangfish.name,
      prompt = "#tj02__yinyangfish-max",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@tj02__yinyangfish", 1)
    room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 2)
  end,
})

return yinyangfish
