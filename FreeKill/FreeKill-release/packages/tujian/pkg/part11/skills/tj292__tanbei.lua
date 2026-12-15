-- General: 军李傕郭汜 (tj292__junlijueguosi) / Skill: 贪狈 (tj292__tanbei)
-- adapted from tenyear/pkg/tenyear_huicui/skills/tanbei.lua (FreeKill community package, GPL-3.0)
-- 改动：配合飞熊军的「异能」（解除游击；飞熊军与目标距离为1时不随机，由你选牌）
local S = require "packages.tujian.pkg.summon_util"

local tanbei = fk.CreateSkill {
  name = "tj292__tanbei",
}

Fk:loadTranslationTable{
  ["tj292__tanbei"] = "贪狈",
  [":tj292__tanbei"] = "出牌阶段限一次，你可以令一名其他角色选择一项：1.你随机获得其区域里一张牌，本回合不能对其使用同名牌；2.你本回合对其使用牌无距离和次数限制。",
  ["#tj292__tanbei"] = "贪狈：令一名其他角色选择：你随机获得其区域里一张牌，或你本回合对其使用牌无距离次数限制",
  ["tj292__tanbei1"] = "%src 随机获得你区域里一张牌，本回合不能对你使用同名牌",
  ["tj292__tanbei2"] = "%src 本回合对你使用牌无距离和次数限制",
  ["@@tj292__tanbei-turn"] = "贪狈",
}

tanbei:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj292__tanbei",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tanbei.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pick = S.yineng and S.yineng(player, target)
    local choices = { "tj292__tanbei2:" .. player.id }
    if not target:isAllNude() then
      table.insert(choices, 1, "tj292__tanbei1:" .. player.id)
    end
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = tanbei.name,
    })
    if choice:startsWith("tj292__tanbei1") then
      local id
      if pick then
        id = room:askToChooseCard(player, { target = target, flag = "hej", skill_name = tanbei.name })
      else
        id = room:tableRandomPick(target:getCardIds("hej"))
      end
      room:addTableMark(player, "tj292__tanbei_ban-turn", { target.id, Fk:getCardById(id).trueName })
      room:obtainCard(player, id, false, fk.ReasonPrey, player, tanbei.name)
    else
      room:addTableMark(player, "tj292__tanbei2-turn", target.id)
      room:setPlayerMark(target, "@@tj292__tanbei-turn", 1)
    end
  end,
})

tanbei:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      table.find(data.tos, function (p)
        return table.contains(player:getTableMark("tj292__tanbei2-turn"), p.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- 牌面：本回合不能对其使用「同名牌」（官方版是不能对其使用任何牌）
tanbei:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and card and table.find(from:getTableMark("tj292__tanbei_ban-turn"), function(v)
      return v[1] == to.id and v[2] == card.trueName
    end) ~= nil
  end,
})

tanbei:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("tj292__tanbei2-turn"), to.id)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("tj292__tanbei2-turn"), to.id)
  end,
})

-- AI（出牌阶段）：选区域里牌最多的敌人（没有牌的敌人也行：其只能让我无距离次数限制地对他出牌）。
tanbei:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("hej") > #best:getCardIds("hej")) then best = p end
    end
    if best then return { {}, { best } }, 50 end
  end,
})
-- 被贪狈的一方：判定区有牌（随机拿走可能是延时锦囊）或体力 ≤ 2 时让对方拿牌，否则让对方本回合无限制出牌。
tanbei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local give = table.find(choices, function(c) return c:startsWith("tj292__tanbei1") end)
    local free = table.find(choices, function(c) return c:startsWith("tj292__tanbei2") end)
    if give and (#ai.player:getCardIds("j") > 0 or ai.player.hp <= 2) then return { give }, 1 end
    return { free or choices[1] }, 1
  end,
})

return tanbei
