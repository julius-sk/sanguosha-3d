-- General: 军李傕郭汜 (tj292__junlijueguosi) / Skill: 狼袭 (tj292__langxi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/langxi.lua (FreeKill community package, GPL-3.0)
-- 改动：配合飞熊军的「异能」（解除游击；飞熊军与目标距离为1时伤害不随机，由你选择0~2）
local S = require "packages.tujian.pkg.summon_util"

local langxi = fk.CreateSkill {
  name = "tj292__langxi",
}

Fk:loadTranslationTable{
  ["tj292__langxi"] = "狼袭",
  [":tj292__langxi"] = "准备阶段，你可以对一名体力值小于或等于你的其他角色造成0-2点随机伤害。",
  ["#tj292__langxi-choose"] = "狼袭：你可以对一名体力值不大于你的其他角色造成0~2点随机伤害",
  ["#tj292__langxi-num"] = "异能：选择狼袭对 %dest 造成的伤害值",
}

langxi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(langxi.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p.hp <= player.hp
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return p.hp <= player.hp
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj292__langxi-choose",
      skill_name = langxi.name,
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
    local n = math.random(0, 2)
    if S.yineng and S.yineng(player, to) then
      n = tonumber(room:askToChoice(player, {
        choices = { "2", "1", "0" },
        skill_name = langxi.name,
        prompt = "#tj292__langxi-num::" .. to.id,
      }))
    end
    if n > 0 then
      room:damage{ from = player, to = to, damage = n, skillName = langxi.name }
    end
  end,
})

-- AI：选体力最少的敌人；“异能”去掉随机时选 2 点。
langxi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
langxi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "2") then return { "2" }, 1 end
    return { choices[1] }, 0
  end,
})

return langxi
