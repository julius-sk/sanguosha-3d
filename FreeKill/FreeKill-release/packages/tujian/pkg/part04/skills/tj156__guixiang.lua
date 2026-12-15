-- General: 族吴苋 (tj156__zuwuxian)
-- Skill: 贵相 (tj156__guixiang)
-- adapted from ol/pkg/menfa/skills/guixiang.lua

local guixiang = fk.CreateSkill{
  name = "tj156__guixiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj156__guixiang"] = "贵相",
  [":tj156__guixiang"] = "锁定技，你回合内的第X+1个非出牌阶段开始前（X为你的手牌上限），你将取消此阶段并改为进行一个额外的出牌阶段。",

  ["#tj156__guixiang-change"] = "%from 的 %arg 被改为了 %arg2",
}

guixiang:addEffect(fk.EventPhaseChanging, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(guixiang.name) and player.room.current == player and
      player:getMark("tj156__guixiang-turn") == 0 and
      data.phase ~= Player.Play and data.phase >= Player.Start and data.phase <= Player.Finish then
      -- non-play phases already carried out this turn
      local n = #player.room.logic:getEventsOfScope(GameEvent.Phase, 999, function(e)
        return e.data.who == player and e.data.phase ~= Player.Play and
          e.data.phase >= Player.Start and e.data.phase <= Player.Finish
      end, Player.HistoryTurn)
      return n == player:getMaxCards()
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj156__guixiang-turn", 1)
    room:sendLog{
      type = "#tj156__guixiang-change",
      from = player.id,
      arg = Util.PhaseStrMapper(data.phase),
      arg2 = "phase_play",
    }
    data.phase = Player.Play
  end,
})

return guixiang
