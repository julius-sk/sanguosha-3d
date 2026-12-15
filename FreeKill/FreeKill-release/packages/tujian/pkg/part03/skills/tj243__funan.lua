-- General: tj243__mouxuezong (谋薛综)  Skill: 复难
-- adapted from mobile/pkg/yj_ex/skills/funan.lua (obtaining the card / follow-up check); the rest is original

local funan = fk.CreateSkill {
  name = "tj243__funan",
}

Fk:loadTranslationTable{
  ["tj243__funan"] = "复难",
  [":tj243__funan"] = "当其他角色使用或打出牌时，若使用或打出本局游戏上一张牌的角色为你，你可以令此牌无效然后获得其使用或打出的牌。当你使用以此法获得的牌结算结束后，若没有其他角色响应此牌，你获得一个阴阳鱼。",

  ["#tj243__funan-invoke"] = "复难：你可以令 %dest 使用或打出的%arg无效，然后获得之",
  ["@@tj243__funan-inhand"] = "复难",
}

-- 阴阳鱼（yin-yang fish）用公共机制：标记 "@tj02__yinyangfish" + 附带技能 "tj02__yinyangfish&"（part02）。

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(funan.name) and target ~= player and
      player.room:getTag("tj243__funan_last") == player.id
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = funan.name,
      prompt = "#tj243__funan-invoke::" .. target.id .. ":" .. data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:setNullified()
    if not player.dead and room:getCardArea(data.card) == Card.Processing then
      room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, funan.name, "@@tj243__funan-inhand")
    end
  end,
}
funan:addEffect(fk.CardUsing, spec)
funan:addEffect(fk.CardResponding, spec)

-- record who used / played the latest card of the game (after the triggers above have been handled)
local record_spec = {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setTag("tj243__funan_last", player.id)
  end,
}
funan:addEffect(fk.CardUsing, record_spec)
funan:addEffect(fk.CardResponding, record_spec)

-- remember that the card being used was obtained by this skill (the in-hand mark is lost when the card leaves the hand)
funan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    if target == player then
      local ids = Card:getIdList(data.card)
      return #ids > 0 and table.every(ids, function(id)
        return Fk:getCardById(id):getMark("@@tj243__funan-inhand") > 0
      end)
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj243__funan = player.id
  end,
})

funan:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(funan.name) and
      data.extra_data and data.extra_data.tj243__funan == player.id and
      (data.cardsResponded == nil or #data.cardsResponded == 0)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj02__yinyangfish", 1)
    room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
  end,
})

funan:addAcquireEffect(function(self, player)
  -- backfill the "latest card" record when the skill appears in the middle of a game
  local room = player.room
  if room:getTag("tj243__funan_last") ~= nil then return end
  local last_id, last_from = 0, nil
  for _, t in ipairs({ GameEvent.UseCard, GameEvent.RespondCard }) do
    local events = room.logic:getEventsByRule(t, 1, Util.TrueFunc, 0)
    if #events > 0 and events[1].id > last_id then
      last_id, last_from = events[1].id, events[1].data.from
    end
  end
  if last_from then
    room:setTag("tj243__funan_last", last_from.id)
  end
end)

-- 只拦敌人的牌（令其无效并拿走）
funan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3] or ""))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return funan
