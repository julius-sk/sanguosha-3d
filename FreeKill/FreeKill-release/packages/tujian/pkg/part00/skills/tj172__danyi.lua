-- General: 郤正 (tj172__xizheng)
-- Skill: 耽意 (tj172__danyi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/danyi.lua (GPL-3.0)
local tj172__danyi = fk.CreateSkill {
  name = "tj172__danyi",
}

Fk:loadTranslationTable{
  ["tj172__danyi"] = "耽意",
  [":tj172__danyi"] = "当你使用牌指定目标后，若此牌与你使用的上一张牌有相同的目标，你可以摸X张牌（X为相同的目标数）。",
}

tj172__danyi:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj172__danyi.name) and data.firstTarget then
      local room = player.room
      local use_event = room.logic:getCurrentEvent()
      local last_tos = {}
      room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
        if e.id < use_event.id then
          local use = e.data
          if use.from == player then
            last_tos = use.tos
            return true
          end
        end
      end, 0)
      if #last_tos == 0 then return false end
      local x = #table.filter(room.players, function (p)
        return table.contains(data.use.tos, p) and table.contains(last_tos, p)
      end)
      if x > 0 then
        event:setCostData(self, {choice = x})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(event:getCostData(self).choice, tj172__danyi.name)
  end,
})

tj172__danyi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj172__danyi
