-- General: 魔华雄 (tj289__mohuaxiong)
-- Skill: 势斩 (tj289__shizhan)
-- adapted from ol/pkg/ol_ex/skills/shizhan.lua (GPL-3.0)
local tj289__shizhan = fk.CreateSkill{
  name = "tj289__shizhan"
}

Fk:loadTranslationTable{
  ["tj289__shizhan"] = "势斩",
  [":tj289__shizhan"] = "出牌阶段限两次，你可以令一名其他角色视为对你使用一张【决斗】。",

  ["#tj289__shizhan"] = "势斩：你可以令一名其他角色视为对你使用【决斗】",
}

tj289__shizhan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj289__shizhan",
  times = function (self, player)
    return player.phase == Player.Play and
      2 + player:getMark("tj289__shizhan-turn") - player:usedSkillTimes(tj289__shizhan.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj289__shizhan.name, Player.HistoryPhase) < 2 + player:getMark("tj289__shizhan-turn")
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isProhibited(player, Fk:cloneCard("duel"))
  end,
  target_num = 1,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:useVirtualCard("duel", nil, target, player, tj289__shizhan.name, true)
  end,
})

-- AI：只对【杀】比自己少的敌人发动（决斗推演按双方【杀】数判胜负），并扣掉打出【杀】的代价
tj289__shizhan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 1,
  think = function(self, ai)
    local duel = Fk:cloneCard("duel")
    duel.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local slashes = #table.filter(p:getHandlyIds(), function(id)
          return Fk:getCardById(id).trueName == "slash"
        end)
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = p, tos = { ai.player }, card = duel }
        end) - 30 * (slashes + 1)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { {}, { best } }, best_val end
  end,
})

return tj289__shizhan
