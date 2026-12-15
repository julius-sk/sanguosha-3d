-- General: 威孙权 (tj183__weisunquan)
-- Skill: 斡衡 (tj183__woheng)
-- adapted from tenyear/pkg/tenyear_wei/skills/woheng.lua (GPL-3.0)
local tj183__woheng = fk.CreateSkill {
  name = "tj183__woheng",
}

Fk:loadTranslationTable {
  ["tj183__woheng"] = "斡衡",
  [":tj183__woheng"] = "出牌阶段或当你受到伤害后，你可以令一名其他角色摸或弃置X张牌（X为此技能本轮发动次数），然后若其手牌数与你不同或X大于3，你摸两张牌，此技能本回合失效。",

  ["@tj183__woheng-round"] = "斡衡",
  ["#tj183__woheng"] = "斡衡：你可以令一名角色摸或弃置%arg张牌",
}

tj183__woheng:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player, selected_cards, selected_targets)
    return "#tj183__woheng:::" .. (player:usedSkillTimes(tj183__woheng.name, Player.HistoryRound) + 1)
  end,
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox { options = { "draw_card", "discard_skill" }, direct_send = true },
  can_use = Util.TrueFunc,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  refresh_interaction = function(self, player, selected_cards, selected_targets)
    if #selected_targets == 0 then return {} end
    if selected_targets[1]:isNude() then
      return { "draw_card" }
    end
    return { "draw_card", "discard_skill" }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = player:usedSkillTimes(tj183__woheng.name, Player.HistoryRound)
    room:setPlayerMark(player, "@tj183__woheng-round", n)
    if self.interaction.data == "draw_card" then
      target:drawCards(n, tj183__woheng.name)
    else
      room:askToDiscard(target, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = tj183__woheng.name,
        cancelable = false,
      })
    end
    if player.dead then return end
    if target:getHandcardNum() ~= player:getHandcardNum() or n > 3 then
      room:invalidateSkill(player, tj183__woheng.name, "-turn")
      player:drawCards(2, tj183__woheng.name)
    end
  end,
})

tj183__woheng:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj183__woheng.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = tj183__woheng.name,
      prompt = "#tj183__woheng:::" .. (player:usedSkillTimes(tj183__woheng.name, Player.HistoryRound) + 1),
      cancelable = true,
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local tos = event:getCostData(self).tos
    local skill = Fk.skills[tj183__woheng.name]
    skill.interaction = skill.interaction or {}
    skill.interaction.data = event:getCostData(self).choice
    skill:onUse(player.room, {
      from = player,
      tos = tos,
    })
  end,
})

-- AI：令队友摸X张或令敌人弃X张（X取提示里的数，也用于“御麾”借用的X=1）；预计手牌数与自己不同（或X>3）时
-- 再算上自己摸两张。收益为正才发动。发动过程中别人被要求弃牌时，转交给弃牌询问自己的策略。
tj183__woheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local n = player:usedSkillTimes(self.skill_name, Player.HistoryRound) + 1
    if ai.command == "AskForUseActiveSkill" then
      n = tonumber(ai.data[2]:split(":")[4]) or n
    end
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local choice, after
      if ai:isFriend(p) then
        choice, after = "draw_card", p:getHandcardNum() + n
      elseif ai:isEnemy(p) and not p:isNude() then
        choice, after = "discard_skill", math.max(0, p:getHandcardNum() - n)
      end
      if choice then
        local v = ai:getBenefitOfEvents(function(logic)
          if choice == "draw_card" then
            logic:drawCards(p, n, self.skill_name)
          else
            logic:throwCard(table.slice(p:getCardIds("he"), 1, n + 1), self.skill_name, p, p)
          end
          if after ~= player:getHandcardNum() or n > 3 then
            logic:drawCards(player, 2, self.skill_name)
          end
        end)
        if v > best_val then best, best_val = { {}, { p }, choice }, v end
      end
    end
    return best, best_val
  end,
})

return tj183__woheng
