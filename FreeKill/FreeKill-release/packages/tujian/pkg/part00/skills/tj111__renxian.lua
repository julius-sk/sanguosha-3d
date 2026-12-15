-- General: 谋刘禅 (tj111__mouliuchan)
-- Skill: 任贤 (tj111__renxian)
-- adapted from overseas/pkg/overseas_if/skills/renxian.lua (GPL-3.0)
local renxian = fk.CreateSkill {
  name = "tj111__renxian",
}

Fk:loadTranslationTable{
  ["tj111__renxian"] = "任贤",
  [":tj111__renxian"] = "出牌阶段结束时，你可以展示所有手牌，并将除【闪】外的所有基本牌（至少一张）交给一名其他角色。若如此做，本回合结束后，其执行一个只有出牌阶段的额外回合。此额外回合中其可以选择获得随机一个“季汉辅臣”的一个普通技能，其只能使用或打出虚拟牌或你以此法交给其的牌，且使用【杀】无次数限制。",

  ["#tj111__renxian-choose"] = "任贤：你可以展示所有手牌，将除【闪】外的所有基本牌交给一名其他角色，其于本回合结束后执行一个只有出牌阶段的额外回合",
  ["#tj111__renxian-skill"] = "任贤：是否于此额外回合内获得“季汉辅臣” %arg 的技能“%arg2”？",
  ["@@tj111__renxian-inhand"] = "任贤",
}

-- the "季汉辅臣" (ministers of Shu-Han); only the ones that exist in the loaded packages are used
local fuchen = {
  "guanyu", "zhangfei", "zhaoyun", "weiyan", "m_ex__weiyan", "masu", "ol__masu", "ol__zhangyiy",
  "jiangwei", "huangzhong", "ol_ex__huangzhong", "ol__jiangwan", "ol__feiyi",
}

local function isNormalSkill(skill)
  for _, tag in ipairs({ Skill.Lord, Skill.Limited, Skill.Wake, Skill.Quest, Skill.Permanent }) do
    if skill:hasTag(tag) then return false end
  end
  return true
end

local function basicCards(player)
  return table.filter(player:getCardIds("h"), function (id)
    return Fk:getCardById(id).type == Card.TypeBasic and Fk:getCardById(id).trueName ~= "jink"
  end)
end

renxian:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(renxian.name) and player.phase == Player.Play and
      #basicCards(player) > 0 and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = renxian.name,
      prompt = "#tj111__renxian-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    player:showCards(player:getCardIds("h"))
    if player.dead or to.dead then return end
    local cards = basicCards(player)
    if #cards == 0 then return end
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, renxian.name, nil, true, player, "@@tj111__renxian-inhand")
    if not to.dead then
      to:gainAnExtraTurn(true, renxian.name, { Player.Play })
    end
  end,
})

renxian:addEffect(fk.TurnStart, {
  can_refresh = Util.TrueFunc,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if target ~= player or data.reason ~= renxian.name then
      for _, id in ipairs(player:getCardIds("h")) do
        room:setCardMark(Fk:getCardById(id), "@@tj111__renxian-inhand", 0)
      end
    else
      room:setPlayerMark(player, "tj111__renxian-turn", 1)
    end
  end,
})

-- in the extra turn, the character may gain one random normal skill of a random "季汉辅臣"
renxian:addEffect(fk.TurnStart, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == renxian.name and not player.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pool = {}
    for _, name in ipairs(fuchen) do
      local general = Fk.generals[name]
      if general then
        local skills = table.filter(general:getSkillNameList(false), function (s)
          return Fk.skills[s] ~= nil and isNormalSkill(Fk.skills[s]) and not player:hasSkill(s, true)
        end)
        if #skills > 0 then
          table.insert(pool, { name, skills })
        end
      end
    end
    if #pool == 0 then return end
    local pick = table.random(pool)
    local skill = table.random(pick[2])
    if room:askToSkillInvoke(player, {
      skill_name = renxian.name,
      prompt = "#tj111__renxian-skill:::" .. pick[1] .. ":" .. skill,
    }) then
      room:handleAddLoseSkills(player, skill)
      local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
      if turn_event then
        turn_event:addCleaner(function()
          room:handleAddLoseSkills(player, "-" .. skill)
        end)
      end
    end
  end,
})

renxian:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope)
    return skill.trueName == "slash_skill" and player:getMark("tj111__renxian-turn") > 0
  end,
})

renxian:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and player:getMark("tj111__renxian-turn") > 0 and not card:isVirtual() and
      card:getMark("@@tj111__renxian-inhand") == 0
  end,
  prohibit_response = function(self, player, card)
    return card and player:getMark("tj111__renxian-turn") > 0 and not card:isVirtual() and
      card:getMark("@@tj111__renxian-inhand") == 0
  end,
})

-- AI：基本牌（除闪）交给体力最多的友方，令其执行额外出牌阶段；自己体力≤2 且要交出【桃】时不发动。
-- 额外回合里问是否获得辅臣技能：总是要
renxian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    if player.hp <= 2 and table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "peach"
    end) then return {}, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp > best.hp) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
renxian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return renxian
