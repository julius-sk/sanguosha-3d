-- General: 关宁 (tj166__guanning)
-- Skill: 龙诵 (tj166__longsong)
-- adapted from tenyear/pkg/tenyear_huicui/skills/longsong.lua (GPL-3.0)
local tj166__longsong = fk.CreateSkill {
  name = "tj166__longsong",
}

Fk:loadTranslationTable {
  ["tj166__longsong"] = "龙诵",
  [":tj166__longsong"] = "出牌阶段开始时，你可以交给或获得一名其他角色一张红色牌，然后你此阶段获得一个“出牌阶段”的技能（优先获得该角色的技能，只能发动一次）。",

  ["#tj166__longsong-invoke"] = "龙诵：交给或获得一名角色一张红色牌，本阶段获得其拥有的一个“出牌阶段”技能",
}

tj166__longsong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj166__longsong.name) and player.phase == Player.Play and
        #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 0,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|heart,diamond",
      prompt = "#tj166__longsong-invoke",
      skill_name = tj166__longsong.name,
      cancelable = true,
    })
    if #tos == 1 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, tj166__longsong.name, nil, false, player)
    else
      cards = table.filter(to:getCardIds("he"), function(id)
        return Fk:getCardById(id).color == Card.Red
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonPrey, tj166__longsong.name, nil, false, player)
      end
    end
    if player.dead then return end

    local tj166__longsong_skills = {}
    if Fk.skill_skels["ty__pingjian"] then
      tj166__longsong_skills = table.simpleClone(Fk.skill_skels["ty__pingjian"].pingjian_skills["play"])
      table.insert(tj166__longsong_skills, "tongli") --PingCode ID:FRE-T336 反馈 关宁可以拿同礼
    end
    local skills = {}
    local ban_list = {} --待定
    for _, s in ipairs(to:getSkillNameList()) do
      if not table.contains(ban_list, s) and not player:hasSkill(s, true) and #Fk.skill_skels[s].tags == 0 then
        local skill = Fk.skills[s]
        if table.contains(tj166__longsong_skills, s) then
          table.insertIfNeed(skills, s)
        elseif skill:isInstanceOf(ActiveSkill) or skill:isInstanceOf(ViewAsSkill) then
          if Fk:translate(":" .. s, "zh_CN"):startsWith("出牌阶段") then
            table.insertIfNeed(skills, s)
          end
        end
      end
    end
    if #skills == 0 then
      skills = table.filter(tj166__longsong_skills, function(skill_name)
        return Fk.skills[skill_name] and not player:hasSkill(skill_name, true)
      end)
    end
    if #skills == 0 then
      -- fallback pool: every loaded untagged active/viewas skill whose text starts with "出牌阶段"
      for name, skel in pairs(Fk.skill_skels) do
        local skill = Fk.skills[name]
        if skill and #skel.tags == 0 and not skel.attached_equip and not skel.mode_skill and
          not name:startsWith("#") and not name:endsWith("&") and not player:hasSkill(name, true) and
          (skill:isInstanceOf(ActiveSkill) or skill:isInstanceOf(ViewAsSkill)) and
          Fk:translate(":" .. name, "zh_CN"):startsWith("出牌阶段") then
          table.insert(skills, name)
        end
      end
      table.sort(skills)
    end
    if #skills > 0 then
      local skill = room:tableRandomPick(skills)
      room:setPlayerMark(player, "tj166__longsong-phase", skill)
      room:handleAddLoseSkills(player, skill)
      room.logic:getCurrentEvent():findParent(GameEvent.Phase):addCleaner(function()
        room:handleAddLoseSkills(player, "-" .. skill)
      end)
    end
  end,
})

tj166__longsong:addEffect(fk.SkillEffect, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj166__longsong-phase") == data.skill:getSkeleton().name
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:invalidateSkill(player, data.skill:getSkeleton().name, "-phase")
  end,
})

-- AI：从敌人处获得红牌，或把最不值钱的红牌交给队友；两者都要有正收益
local function longsongPlan(ai)
  if ai.mem.longsong ~= nil then return ai.mem.longsong end
  local player, plan, best = ai.player, false, 0
  local reds = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).color == Card.Red end)
  ai:sortCards(reds, "keep_value")
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isEnemy(p) then
      local theirs = table.filter(p:getCardIds("he"), function(id) return Fk:getCardById(id).color == Card.Red end)
      if #theirs > 0 then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:obtainCard(player, theirs[1], false, fk.ReasonPrey, player, tj166__longsong.name)
        end)
        if v > best then plan, best = { p, {} }, v end
      end
    elseif #reds > 0 then
      local v = ai:getBenefitOfEvents(function(logic)
        logic:obtainCard(p, reds[1], false, fk.ReasonGive, player, tj166__longsong.name)
      end)
      if v > best then plan, best = { p, { reds[1] } }, v end
    end
  end
  ai.mem.longsong = plan
  return plan
end

tj166__longsong:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = longsongPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = longsongPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj166__longsong
