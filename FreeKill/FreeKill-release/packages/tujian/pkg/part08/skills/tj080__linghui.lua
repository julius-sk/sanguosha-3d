-- General: 柏灵筠 (tj080__bailingyun)
-- Skill: 灵慧 (tj080__linghui)
-- adapted from tenyear/pkg/tenyear_huicui/skills/linghui.lua

local tj080__linghui = fk.CreateSkill {
  name = "tj080__linghui",
}

Fk:loadTranslationTable{
  ["tj080__linghui"] = "灵慧",
  [":tj080__linghui"] = "一名角色的结束阶段，若其为你或本回合有角色进入过濒死状态，你可以观看牌堆顶的三张牌，然后可以使用其中一张牌并随机获得剩余的一张。",

  ["#tj080__linghui-use"] = "灵慧：你可以使用其中的一张牌，然后获得剩余的随机一张",

}

tj080__linghui:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj080__linghui.name) and target.phase == Player.Finish and
      (target == player or #player.room.logic:getEventsOfScope(GameEvent.Dying, 1, Util.TrueFunc, Player.HistoryTurn) > 0)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:getNCards(3)
    room:turnOverCardsFromDrawPile(player, ids, tj080__linghui.name, false)
    local use = room:askToUseRealCard(player, {
      pattern = ids,
      skill_name = tj080__linghui.name,
      prompt = "#tj080__linghui-use",
      extra_data = {
        bypass_times = true,
        expand_pile = ids,
        extraUse = true,
      },
    })
    ids = table.filter(ids, function (id)
      return room:getCardArea(id) == Card.Processing
    end)
    if not player.dead and use then
      if #ids > 0 then
        room:obtainCard(player, room:tableRandomPick(ids), false, fk.ReasonJustMove, player, tj080__linghui.name)
      end
    end
    room:returnCardsToDrawPile(player, ids, tj080__linghui.name, "top", false)
  end,
})

tj080__linghui:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj080__linghui
