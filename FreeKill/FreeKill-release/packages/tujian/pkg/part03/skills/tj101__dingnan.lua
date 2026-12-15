-- General: tj101__mouzhugeliang (谋诸葛亮)  Skill: 定南
-- adapted from tenyear/pkg/tenyear_mou/skills/dingnan.lua (FreeKill community package, GPL-3.0)

local tj101__dingnan = fk.CreateSkill {
  name = "tj101__dingnan",
}

Fk:loadTranslationTable{
  ["tj101__dingnan"] = "定南",
  [":tj101__dingnan"] = "出牌阶段限一次，你可以令任意名角色依次打出一张【杀】，否则受到1点伤害。",

  ["#tj101__dingnan"] = "定南：令任意名角色依次打出一张【杀】，否则其受到1点伤害",
  ["#tj101__dingnan-response"] = "定南：请打出一张【杀】，否则受到1点伤害",

}

tj101__dingnan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj101__dingnan",
  card_num = 0,
  min_target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(tj101__dingnan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.TrueFunc,
  on_use = function (self, room, effect)
    local tos = effect.tos
    room:sortByAction(tos)
    table.forEach(tos, function(p)
      if p:isAlive() then
        local response = room:askToResponse(p, {
          pattern = "slash",
          skill_name = tj101__dingnan.name,
          prompt = "#tj101__dingnan-response",
        })
        if response then
          room:responseCard(response)
        end
        if not (response and not response.nullified) and not p.dead then
          room:damage{
            to = p,
            damage = 1,
            skillName = tj101__dingnan.name,
          }
        end
      end
    end)
  end,
})

-- 点所有敌人
tj101__dingnan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #tos == 0 then return nil end
    return { {}, tos }, 100 * #tos
  end,
})

return tj101__dingnan
