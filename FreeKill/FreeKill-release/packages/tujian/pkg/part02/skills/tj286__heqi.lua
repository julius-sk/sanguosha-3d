-- General: 威马腾 (tj286__weimateng) / Skill: 合骑 (tj286__heqi)
-- adapted from tenyear/pkg/tenyear_wei/skills/heqi.lua (FreeKill community package, GPL-3.0)

local heqi = fk.CreateSkill {
  name = "tj286__heqi",
}

Fk:loadTranslationTable{
  ["tj286__heqi"] = "合骑",
  [":tj286__heqi"] = "游戏开始时，你获得3个“骑”，你不以此法使用【杀】结算后，可视为对拥有“骑”的其他角色使用X张【杀】(X为该角色“骑”的数量，此【杀】造成的伤害无伤害来源），你对拥有“骑”的角色使用牌无距离制。",

  ["@tj286__heqi"] = "骑",
  ["#tj286__heqi-invoke"] = "合骑：你可以视为对拥有“骑”的其他角色使用【杀】（无来源伤害）",

}

heqi:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@tj286__heqi", 0)
end)

heqi:addEffect(fk.GameStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(heqi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj286__heqi", 3)
  end,
})

heqi:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(heqi.name) and
      data.card.trueName == "slash" and
      not table.contains(data.card.skillNames, heqi.name) and
      table.find(player.room.alive_players, function(p)
        return p ~= player and p:getMark("@tj286__heqi") > 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = heqi.name,
      prompt = "#tj286__heqi-invoke",
    }) then
      event:setCostData(self, {
        tos = table.filter(room:getAlivePlayers(), function(p)
          return p ~= player and p:getMark("@tj286__heqi") > 0
        end)
      })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    --神秘逆序结算
    local tos = table.reverse(event:getCostData(self).tos)
    for _, p in ipairs(tos) do
      if player.dead then break end
      for _ = 1, p:getMark("@tj286__heqi"), 1 do
        if player.dead or p.dead then break end
        if room:useVirtualCard("slash", {}, player, p, heqi.name, true) == nil then break end
      end
    end
  end,
})

heqi:addEffect(fk.PreDamage, {
  is_delay_effect = true,
  mute = true,
  can_refresh = function(self, event, target, player, data)
    if not data.card or player ~= data.to then
      return false
    end

    local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if not use then
      return false
    end

    return table.contains(use.data.card.skillNames, heqi.name)
  end,
  on_refresh = function(self, event, target, player, data)
    data.from = nil
  end,
})

heqi:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return player:hasSkill(heqi.name) and to and to:getMark("@tj286__heqi") > 0
  end,
})

heqi:addLoseEffect(function(self, player)
  local room = player.room
  if table.every(room.alive_players, function(p)
    return not p:hasSkill(heqi.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      room:setPlayerMark(p, "@tj286__heqi", 0)
    end
  end
end)

-- AI: 有“骑”的敌人比有“骑”的队友多（按“骑”数加权，队友算 1.5 倍）才发动
heqi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local score = 0
    for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
      local n = p:getMark("@tj286__heqi")
      if ai:isEnemy(p) then score = score + n elseif ai:isFriend(p) then score = score - 1.5 * n end
    end
    return score > 0
  end,
})

return heqi
