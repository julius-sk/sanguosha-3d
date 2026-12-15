-- General: tj257__mouluotong (谋骆统)  Skill: tj257__juce (举策)
-- adapted from tenyear/tenyear_mou/skills/juce.lua
local juce = fk.CreateSkill {
  name = "tj257__juce",
}

Fk:loadTranslationTable{
  ["tj257__juce"] = "举策",
  [":tj257__juce"] = "你于回合内首次使用基本或普通锦囊牌指定目标时，可多选择一个目标。若如此做，该角色下回合使用的首张基本或普通锦囊牌须额外指定你为目标。",

  ["#tj257__juce-choose"] = "举策：你可以为%arg增加一个目标，其下回合第一次使用牌额外指定你为目标",
  ["@@tj257__juce"] = "举策",

}

juce:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(juce.name) and data.firstTarget and room.current == data.from and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) then
      if player ~= data.from and
        (data.from.dead or not table.contains(data.from:getTableMark("@@tj257__juce"), player)) then
        return false
      end
      local logic = room.logic
      local use_e = logic:getCurrentEvent()
      local mark = data.from:getMark("tj257__juce_record-turn")
      if mark == 0 then
        logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          local use = e.data
          if use.from == data.from and (use.card.type == Card.TypeBasic or use.card:isCommonTrick()) then
            mark = e.id
            room:setPlayerMark(data.from, "tj257__juce_record-turn", mark)
            return true
          end
        end, Player.HistoryTurn)
      end
      if mark == use_e.id then
        local tos = data:getExtraTargets({ bypass_distances = true })
        if player == data.from then
          return table.find(tos, function(p)
            return p ~= player
          end)
        else
          return table.contains(tos, player)
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if player == data.from then
      local tos = data:getExtraTargets({ bypass_distances = true })
      table.removeOne(tos, player)
      local to = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = 1,
        prompt = "#tj257__juce-choose:::"..data.card:toLogString(),
        skill_name = juce.name,
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to })
        return true
      end
    else
      event:setCostData(self, { mute = true })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    if player == data.from then
      local to = event:getCostData(self).tos[1]
      data:addTarget(to)
      player.room:addTableMarkIfNeed(to, "@@tj257__juce", player)
    else
      data:addTarget(player)
    end
  end,
})

juce:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj257__juce") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj257__juce", 0)
  end,
})

-- AI: add the extra target the simulation likes best (enemies for harmful cards, friends for helpful ones);
-- a small margin covers the price (that player's next card must also target us)
juce:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return {} end
    local card = e.data.card
    if card.skill:getMinTargetNum(ai.player) >= 2 then return {} end -- 借刀: an added target would lack its victim
    local best, best_val = nil, 30
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if not best then return {} end
    return { best }, best_val
  end,
})

return juce
