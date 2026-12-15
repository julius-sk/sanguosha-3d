-- General: 夏侯霸 (tj140__xiahouba) / Skill: 挑衅（由豹变获得）
-- adapted from offline_new/pkg/ofl_mou/skills/tiaoxin.lua (FreeKill community package, GPL-3.0)
-- 牌面「若你未受到伤害」：按此【杀】是否对你造成过伤害判断。
local tiaoxin = fk.CreateSkill {
  name = "tj140__tiaoxin",
}

Fk:loadTranslationTable{
  ["tj140__tiaoxin"] = "挑衅",
  [":tj140__tiaoxin"] = "出牌阶段限一次，你可以令至多X名其他角色依次选择一项(X为你的当前体力值)：1.对你使用一张无距离限制的【杀】，若你未受到伤害，你获得其一张牌；2.令你获得其一张牌。",

  ["#tj140__tiaoxin"] = "挑衅：令至多%arg名其他角色选择是否对你使用【杀】，若你未受到伤害，你获得其一张牌",
  ["#tj140__tiaoxin-use"] = "挑衅：对 %src 使用一张【杀】（无距离限制），若其未受到伤害，其获得你一张牌；不使用则其获得你一张牌",
}

tiaoxin:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player)
    return "#tj140__tiaoxin:::" .. player.hp
  end,
  card_num = 0,
  min_target_num = 1,
  max_target_num = function(self, player)
    return player.hp
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tiaoxin.name, Player.HistoryPhase) == 0 and player.hp > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected < player.hp and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    for _, target in ipairs(targets) do
      if player.dead then return end
      if not target.dead then
        local use = room:askToUseCard(target, {
          skill_name = tiaoxin.name,
          pattern = "slash",
          prompt = "#tj140__tiaoxin-use:" .. player.id,
          extra_data = {
            bypass_distances = true,
            bypass_times = true,
            exclusive_targets = { player.id },
          },
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        end
        local hurt = use and use.damageDealt and use.damageDealt[player]
        if not hurt and not player.dead and not target.dead and not target:isNude() then
          local card = room:askToChooseCard(player, {
            target = target,
            skill_name = tiaoxin.name,
            flag = "he",
          })
          room:obtainCard(player, card, false, fk.ReasonPrey, player, tiaoxin.name)
        end
      end
    end
  end,
})

-- AI：体力至少 2 时，挑衅手牌最少的有牌敌人（至多 X 名）
local U12 = require "packages.tujian.pkg.part12.p12_util"
tiaoxin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local fw, r, v = U12.aiForward(self, ai)
    if fw then return r, v end
    local player = ai.player
    if player.hp < 2 then return end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) and not p:isNude() end)
    if #tos == 0 then return end
    table.sort(tos, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    tos = table.slice(tos, 1, player.hp + 1)
    return { {}, tos }, 40 * #tos
  end,
})

return tiaoxin
