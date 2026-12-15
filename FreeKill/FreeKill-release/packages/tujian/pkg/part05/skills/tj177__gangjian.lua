-- 庞宏 (tj177__panghong) / 刚简 (tj177__gangjian)
-- adapted from tenyear/pkg/tenyear_huicui/skills/gangjian.lua (FreeKill community package, GPL-3.0)

local tj177__gangjian = fk.CreateSkill {
  name = "tj177__gangjian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj177__gangjian"] = "刚简",
  [":tj177__gangjian"] = "锁定技，每个回合结束时，若你本回合未受到过伤害，你摸X张牌。（X为本回合展示过的牌数至多为5）",

}

tj177__gangjian:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj177__gangjian.name) and
      player:getMark("tj177__gangjian-turn") > 0 and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.to == player
      end, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    -- X = number of cards shown this turn (recorded below), at most 5
    player:drawCards(math.min(player:getMark("tj177__gangjian-turn"), 5), tj177__gangjian.name)
  end,
})

tj177__gangjian:addEffect(fk.CardShown, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj177__gangjian.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj177__gangjian-turn", #data.cardIds)
  end,
})

return tj177__gangjian
