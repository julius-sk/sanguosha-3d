-- General: 界吕蒙 (tj187__jielvmeng) / Skill: 博图 (tj187__botu)
-- original (name after ol/pkg/ol_ex/skills/botu.lua)
local botu = fk.CreateSkill{
  name = "tj187__botu",
}

Fk:loadTranslationTable {
  ["tj187__botu"] = "博图",
  [":tj187__botu"] = "结束阶段，若你于出牌阶段内使用过不少于四种花色或四种字数的牌且你本回合未发动过“涉猎”，你可以执行一个额外的摸牌阶段和出牌阶段。",

  ["#tj187__botu-invoke"] = "博图：你可以执行一个额外的摸牌阶段和出牌阶段",
}

botu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(botu.name) and player.phase == Player.Finish and
      player:usedSkillTimes("tj187__shelie", Player.HistoryTurn) == 0 then
      local suits, lengths = {}, {}
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        if use.from == player then
          local phase_event = e:findParent(GameEvent.Phase)
          if phase_event and phase_event.data.phase == Player.Play then
            if use.card.suit ~= Card.NoSuit then
              table.insertIfNeed(suits, use.card.suit)
            end
            table.insertIfNeed(lengths, use.card:getNameLength())
          end
        end
      end, Player.HistoryTurn)
      return #suits >= 4 or #lengths >= 4
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = botu.name,
      prompt = "#tj187__botu-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraPhase(Player.Draw, botu.name)
    player:gainAnExtraPhase(Player.Play, botu.name)
  end,
})

-- AI: extra draw + play phase is pure gain
botu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return botu
