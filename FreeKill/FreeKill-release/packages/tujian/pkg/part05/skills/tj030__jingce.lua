-- 郭淮 (tj030__guohuai) / 精策 (tj030__jingce)
-- original (event scanning modelled on ol/pkg/ol_exyj/skills/jingce.lua, GPL-3.0)

local tj030__jingce = fk.CreateSkill {
  name = "tj030__jingce",
}

Fk:loadTranslationTable{
  ["tj030__jingce"] = "精策",
  [":tj030__jingce"] = "结束阶段，若你于此回合内使用过的牌数不小于你的体力值且你于此回合内使用过的牌的花色数：小于你的体力值，你可以在此阶段之后获得一个额外的摸牌阶段或出牌阶段；不小于你的体力值，你可在此阶段之后获得一个额外的摸牌阶段和一个额外的出牌阶段。",

  ["#tj030__jingce-choice"] = "精策：你可以在此阶段后获得一个额外的摸牌阶段或出牌阶段",
  ["#tj030__jingce-invoke"] = "精策：你可以在此阶段后获得一个额外的摸牌阶段和一个额外的出牌阶段",
  ["tj030__jingce_draw"] = "额外的摸牌阶段",
  ["tj030__jingce_play"] = "额外的出牌阶段",
}

-- number of cards used and number of distinct suits used by the player this turn
local function usedInfo(player)
  local n, suits = 0, {}
  player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
    local use = e.data
    if use.from == player then
      n = n + 1
      if use.card.suit ~= Card.NoSuit then
        table.insertIfNeed(suits, use.card.suit)
      end
    end
  end, Player.HistoryTurn)
  return n, #suits
end

tj030__jingce:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj030__jingce.name) and player.phase == Player.Finish then
      local n = usedInfo(player)
      return n >= player.hp
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local _, suits = usedInfo(player)
    if suits < player.hp then
      local choice = room:askToChoice(player, {
        choices = { "tj030__jingce_draw", "tj030__jingce_play", "Cancel" },
        skill_name = tj030__jingce.name,
        prompt = "#tj030__jingce-choice",
      })
      if choice == "tj030__jingce_draw" or choice == "tj030__jingce_play" then
        event:setCostData(self, { choice = choice })
        return true
      end
    elseif room:askToSkillInvoke(player, {
      skill_name = tj030__jingce.name,
      prompt = "#tj030__jingce-invoke",
    }) then
      event:setCostData(self, { choice = "both" })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    if choice ~= "tj030__jingce_play" then
      player:gainAnExtraPhase(Player.Draw, tj030__jingce.name, true)
    end
    if choice ~= "tj030__jingce_draw" then
      player:gainAnExtraPhase(Player.Play, tj030__jingce.name, true)
    end
  end,
})

-- AI：两个都要时总是发动
tj030__jingce:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

-- AI：二选一时，手牌多（>=4）要额外出牌阶段，否则要额外摸牌阶段
tj030__jingce:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if ai.player:getHandcardNum() >= 4 then return { "tj030__jingce_play" }, 1 end
    return { "tj030__jingce_draw" }, 1
  end,
})

return tj030__jingce
