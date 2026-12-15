-- General: 谋刘备 (tj094__mouliubei) / Skill: 激将
-- adapted from mobile/pkg/mobile_mougong/skills/jijiang.lua (GPL-3.0)：去掉「体力值不小于你」的限制。
local jijiang = fk.CreateSkill({
  name = "tj094__jijiang",
  tags = { Skill.Lord },
})

Fk:loadTranslationTable{
  ["tj094__jijiang"] = "激将",
  [":tj094__jijiang"] = "主公技，出牌阶段结束时，你可以令一名其他蜀势力角色选择一项：1.跳过下一个出牌阶段；2.视为对其攻击范围内你指定的一名角色使用一张【杀】。",

  ["#tj094__jijiang-choose"] = "激将：选择一名蜀势力角色，其需视为对你指定角色使用【杀】或跳过下个出牌阶段",
  ["tj094__jijiang_slash"] = "视为对 %src 使用一张【杀】",
  ["tj094__jijiang_skip"] = "跳过下一个出牌阶段",
  ["@@tj094__jijiang_skip"] = "跳过出牌阶段",
}

jijiang:addAuxActiveSkill("#tj094__jijiang_active", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected > 1 or to_select == player then return false end
    if #selected == 0 then
      return to_select.kingdom == "shu"
    else
      return selected[1]:inMyAttackRange(to_select)
    end
  end,
})

jijiang:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jijiang.name) and player.phase == Player.Play and
      #player.room.alive_players > 2 and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p.kingdom == "shu"
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj094__jijiang_active",
      prompt = "#tj094__jijiang-choose",
    })
    if success and dat then
      event:setCostData(self, { tos = { dat.targets[1] }, extra_data = { dat.targets[2] } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = event:getCostData(self).tos[1]
    local victim = event:getCostData(self).extra_data[1]
    room:doIndicate(from, { victim })
    local choices = { "tj094__jijiang_skip" }
    if not from:prohibitUse(Fk:cloneCard("slash")) and not from:isProhibited(victim, Fk:cloneCard("slash")) then
      table.insert(choices, 1, "tj094__jijiang_slash:" .. victim.id)
    end
    if room:askToChoice(from, {
      choices = choices,
      skill_name = jijiang.name,
    }) == "tj094__jijiang_skip" then
      room:setPlayerMark(from, "@@tj094__jijiang_skip", 1)
    else
      room:useVirtualCard("slash", nil, from, victim, jijiang.name, true)
    end
  end,
})

jijiang:addEffect(fk.EventPhaseChanging, {
  priority = 10,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target:getMark("@@tj094__jijiang_skip") > 0 and data.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(target, "@@tj094__jijiang_skip", 0)
    data.skipped = true
  end,
})

-- AI：优先让蜀势力队友对敌人出杀；没有就让蜀势力敌人「对其队友出杀或跳过出牌阶段」。
-- 被激将的一方：目标不是队友就出杀，否则跳过出牌阶段
jijiang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local fallback
    for _, p in ipairs(ai:getEnabledTargets()) do
      ai:selectTarget(p, true)
      for _, v in ipairs(ai:getEnabledTargets()) do
        if ai:isFriend(p) and ai:isEnemy(v) then
          ai:selectTarget(p, false)
          return { {}, { p, v } }, 1
        elseif not fallback and ai:isEnemy(p) and ai:isEnemy(v) then
          fallback = { {}, { p, v } }
        end
      end
      ai:selectTarget(p, false)
    end
    return fallback, fallback and 1 or 0
  end,
})
jijiang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj094__jijiang_slash") then
        local victim = ai.room:getPlayerById(tonumber(c:split(":")[2]))
        if victim and not ai:isFriend(victim) then return { c }, 1 end
      end
    end
    return { "tj094__jijiang_skip" }, 0
  end,
})

return jijiang
