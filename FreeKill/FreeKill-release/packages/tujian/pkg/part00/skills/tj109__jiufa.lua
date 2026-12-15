-- General: 界姜维 (tj109__jiejiangwei)
-- Skill: 九伐 (tj109__jiufa)
-- original
local jiufa = fk.CreateSkill {
  name = "tj109__jiufa",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj109__jiufa"] = "九伐",
  [":tj109__jiufa"] = "限定技，一名角色的回合结束时，你可以减9点体力上限。若如此做，你视为使用至多九张火【杀】。",

  ["#tj109__jiufa-invoke"] = "九伐：是否减9点体力上限，视为使用至多九张火【杀】？",
  ["#tj109__jiufa-use"] = "九伐：你可以视为使用火【杀】（第%arg张，共9张）",
}

jiufa:addEffect(fk.TurnEnd, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    -- the cost must be payable in full
    return player:hasSkill(jiufa.name) and player.maxHp >= 9 and
      player:usedSkillTimes(jiufa.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiufa.name,
      prompt = "#tj109__jiufa-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -9)
    for i = 1, 9 do
      if player.dead then return end
      local use = room:askToUseVirtualCard(player, {
        name = "fire__slash",
        skill_name = jiufa.name,
        prompt = "#tj109__jiufa-use:::" .. i,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if use == nil then break end
    end
  end,
})

-- AI：减9上限后至少还剩2点上限、且有能【杀】到的敌人才发动；每张火【杀】打收益最高的敌人，没有就停
jiufa:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    if player.maxHp - 9 < 2 then return false end
    local card = Fk:cloneCard("fire__slash")
    card.skillName = self.skill_name
    return table.find(card:getAvailableTargets(player, { bypass_times = true }), function(p)
      return ai:isEnemy(p)
    end) ~= nil
  end,
})
jiufa:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then return nil end
    local card = Fk:cloneCard("fire__slash")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { {}, { best } }, best_val end
    return nil
  end,
})

return jiufa
