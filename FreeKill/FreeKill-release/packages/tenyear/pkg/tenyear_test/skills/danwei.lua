
local danwei = fk.CreateSkill {
  name = "danwei",
}

Fk:loadTranslationTable {
  ["danwei"] = "胆卫",
  [":danwei"] = "你每回合首次成为自己或其他角色使用牌的目标时，可以摸此牌目标数张牌。",

  ["#danwei-invoke"] = "胆卫：你可以摸%arg张牌",

  ["$danwei1"] = "",
  ["$danwei2"] = "",
}

danwei:addEffect(fk.TargetConfirming, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(danwei.name) and data.from then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        if table.contains(e.data.tos, player) then
          if target == player then
            return e.data.from == player
          else
            return e.data.from and e.data.from ~= player
          end
        end
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].id == player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true).id
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = danwei.name,
      prompt = "#danwei-invoke:::" .. #data.use.tos,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(#data.use.tos, danwei.name)
  end,
})

local AI = Fk.Ltk.AI
danwei:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return danwei
