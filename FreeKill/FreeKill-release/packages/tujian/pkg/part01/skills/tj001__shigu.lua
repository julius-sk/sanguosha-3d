-- General: tj001__mocaocao (魔曹操)  Skill: tj001__shigu (似故)
-- original
-- 判定结果按点数对应技能，取自网站上的技能卡「魔曹操·似故」（用户 2026-12-11 指明）：
-- A 智迟 / 2 刚烈 / 3 反馈 / 4 遗计 / 5 节命 / 6 放逐 / 7 矢北 / 8 称象 / 9 智愚 / 10 鸡肋 / J 贲育 / Q 筹策 / K 武魂。
-- 每个点数列出与技能卡文字相符的官方技能内部名，取第一个已加载的。
local skill = fk.CreateSkill {
  name = "tj001__shigu",
}

Fk:loadTranslationTable{
  ["tj001__shigu"] = "似故",
  [":tj001__shigu"] = "出牌阶段限一次，你可以令一名其他角色判定并对其造成两次1点伤害，期间其根据结果视为拥有对应的“受到伤害后”的技能。",

  ["#tj001__shigu"] = "似故：令一名其他角色判定，对其造成两次1点伤害，期间其视为拥有对应技能（按判定牌点数，见技能卡）",
}

local number_skills = {
  [1] = { "zhichi" },
  [2] = { "ex__ganglie", "wzzz__ganglie", "ganglie" },
  [3] = { "ex__fankui", "fankui" },
  [4] = { "ex__yiji", "yiji" },
  [5] = { "ol_ex__jieming", "jieming" },
  [6] = { "fangzhu" },
  [7] = { "shibei" },
  [8] = { "ty_ex__chengxiang", "chengxiang" },
  [9] = { "zhiyu" },
  [10] = { "ty__jilei", "jilei" },
  [11] = { "benyu" },
  [12] = { "chouce" },
  [13] = { "wuhun" },
}

skill:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj001__shigu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(skill.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local judge = {
      who = to,
      reason = skill.name,
      pattern = ".",
    }
    room:judge(judge)
    if to.dead then return end
    local gained
    local name
    for _, n in ipairs(judge.card and number_skills[judge.card.number] or {}) do
      if Fk.skills[n] then name = n break end
    end
    if name and Fk.skills[name] and not to:hasSkill(name, true) then
      gained = name
      room:handleAddLoseSkills(to, name, nil, true, false)
    end
    for _ = 1, 2 do
      if to.dead then break end
      room:damage{
        from = (not player.dead) and player or nil,
        to = to,
        damage = 1,
        skillName = skill.name,
      }
    end
    if gained and not to.dead then
      room:handleAddLoseSkills(to, "-" .. gained, nil, true, false)
    end
  end,
})

-- AI：对收益最高的敌人（两次 1 点伤害）发动。
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
          logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
        end)
        if v > best_v then best, best_v = p, v end
      end
    end
    if best then return { {}, { best } }, best_v end
  end,
})

return skill
