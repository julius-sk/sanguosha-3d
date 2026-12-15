-- General: 夏侯霸 (tj140__xiahouba) / Skill: 精策（由豹变获得）
-- adapted from tenyear/pkg/tenyear_ex/skills/jingce.lua (FreeKill community package, GPL-3.0)
local jingce = fk.CreateSkill {
  name = "tj140__jingce",
}

Fk:loadTranslationTable{
  ["tj140__jingce"] = "精策",
  [":tj140__jingce"] = "结束阶段，若你本回合使用过的牌数不小于体力值，你可以在此阶段结束后执行一个摸牌阶段或出牌阶段（若你本回合使用过的牌的花色数也不小于体力值，改为两个阶段均执行）。",

  ["#tj140__jingce-choice"] = "精策：选择要执行的额外阶段",
}

jingce:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jingce.name) and player.phase == Player.Finish and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, math.max(player.hp, 1), function(e)
        return e.data.from == player
      end, Player.HistoryTurn) >= player.hp
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      if e.data.from == player then
        table.insertIfNeed(suits, e.data.card.suit)
      end
    end, Player.HistoryTurn)
    table.removeOne(suits, Card.NoSuit)
    if #suits >= player.hp then
      player:gainAnExtraPhase(Player.Play)
      player:gainAnExtraPhase(Player.Draw)
    else
      local choice = room:askToChoice(player, {
        choices = { "phase_draw", "phase_play" },
        skill_name = jingce.name,
        prompt = "#tj140__jingce-choice",
      })
      player:gainAnExtraPhase(choice == "phase_draw" and Player.Draw or Player.Play)
    end
  end,
})

-- AI：总是发动；手牌少就要摸牌阶段，否则要出牌阶段
jingce:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
jingce:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if ai.player:getHandcardNum() >= 3 and table.contains(ai.data[1], "phase_play") then return { "phase_play" }, 1 end
    return { "phase_draw" }, 1
  end,
})

return jingce
