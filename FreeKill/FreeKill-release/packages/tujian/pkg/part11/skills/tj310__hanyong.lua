-- General: 军兀突骨 (tj310__junwutugu) / Skill: 悍勇 (tj310__hanyong)  -- original
local S = require "packages.tujian.pkg.summon_util"

local hanyong = fk.CreateSkill {
  name = "tj310__hanyong",
}

Fk:loadTranslationTable{
  ["tj310__hanyong"] = "悍勇",
  [":tj310__hanyong"] = "① 每回合限一次，当你成为其他角色使用牌的目标时，若你的当前体力值是X的整数倍时（X为该角色的体力上限），你可以失去X点体力发动“蛮兵”的召唤效果并视为使用一张【南蛮入侵】。②本局游戏任意角色使用的【南蛮入侵】每累计造成4点伤害时，你可以回复一点体力然后将一个“藤甲兵”的座次移动1。",
  ["#tj310__hanyong-invoke"] = "悍勇：你可以失去%arg点体力，发动“蛮兵”的召唤效果并视为使用【南蛮入侵】",
  ["#tj310__hanyong-recover"] = "悍勇：【南蛮入侵】累计造成了4点伤害，你可以回复1点体力并移动一个“藤甲兵”",
  ["#tj310__hanyong-unit"] = "悍勇：选择一个“藤甲兵”，将其座次移动1",
}

hanyong:addEffect(fk.TargetConfirming, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hanyong.name) and data.from and data.from ~= player and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      data.from.maxHp > 0 and player.hp > 0 and player.hp % data.from.maxHp == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = hanyong.name,
      prompt = "#tj310__hanyong-invoke:::" .. data.from.maxHp,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, data.from.maxHp, hanyong.name)
    if player.dead then return end
    S.resummon(player, "tj310__manbing")
    if player.dead then return end
    local card = Fk:cloneCard("savage_assault")
    card.skillName = hanyong.name
    local tos = table.filter(room:getOtherPlayers(player), function(p)
      return not player:isProhibited(p, card)
    end)
    if #tos > 0 then
      room:useVirtualCard("savage_assault", nil, player, tos, hanyong.name, true)
    end
  end,
})

hanyong:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(hanyong.name) and data.card and data.card.trueName == "savage_assault") then return false end
    -- 全场累计，记在房间的横幅数据里；每满 4 点结算一次
    local room = player.room
    local key = "tj310__hanyong_" .. player.id
    local seen = player:getMark("tj310__hanyong_seen")
    local total = room:getBanner("tj310__savage_damage") or 0
    return total // 4 > seen
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj310__hanyong_seen", (room:getBanner("tj310__savage_damage") or 0) // 4)
    return room:askToSkillInvoke(player, { skill_name = hanyong.name, prompt = "#tj310__hanyong-recover" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover{ who = player, num = 1, recoverBy = player, skillName = hanyong.name }
    end
    if player.dead then return end
    local units = S.unitsOf(player, "tj310__tengjiabing")
    if #units == 0 then return end
    local unit = units[1]
    if #units > 1 then
      local tos = room:askToChoosePlayers(player, {
        targets = units, min_num = 1, max_num = 1,
        prompt = "#tj310__hanyong-unit", skill_name = hanyong.name, cancelable = true,
      })
      unit = tos[1]
    end
    if unit then S.askShift(player, unit, hanyong.name) end
  end,
})

-- 统计本局【南蛮入侵】造成的伤害（先于上面的触发技执行）
hanyong:addEffect(fk.Damage, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return player == player.room.players[1] and data.card and data.card.trueName == "savage_assault"
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setBanner("tj310__savage_damage", (room:getBanner("tj310__savage_damage") or 0) + data.damage)
  end,
})

-- AI ①：失去 X 点体力召唤藤甲兵并视为使用【南蛮入侵】——失去后体力仍 > 3 才发动（兀突骨体力多，失去体力还会摸牌）。
-- ②：回复体力总是发动。
hanyong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or prompt:startsWith("#tj310__hanyong-recover") then return true end
    local x = tonumber(prompt:split(":")[4]) or 99
    return ai.player.hp - x > 3
  end,
})
hanyong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local t = ai:getEnabledTargets()
    if #t > 0 then return { t[1] }, 1 end
    return {}, 0
  end,
})
-- 藤甲兵移动 1 格：哪个方向能让上家/下家中的敌人更多就往哪边，不能更多就不动。
local function enemies(ai, a, b)
  return (ai:isEnemy(a) and 1 or 0) + (ai:isEnemy(b) and 1 or 0)
end
hanyong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local unit = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[2]) or 0)
    if not (unit and table.contains(choices, "tj_summon_shift_next")) then
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local nxt, lst = unit:getNextAlive(), unit:getLastAlive()
    local now = enemies(ai, nxt, lst)
    local to_next = enemies(ai, nxt, nxt:getNextAlive())
    local to_last = enemies(ai, lst, lst:getLastAlive())
    if to_next > now and to_next >= to_last then return { "tj_summon_shift_next" }, 1 end
    if to_last > now then return { "tj_summon_shift_last" }, 1 end
    return { "Cancel" }, 0
  end,
})

return hanyong
