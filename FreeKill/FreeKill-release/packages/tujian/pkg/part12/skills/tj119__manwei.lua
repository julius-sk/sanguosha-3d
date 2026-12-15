-- General: 沙摩柯 (tj119__shamoke) / Skill: 蛮威
-- original；连招技的记录方式参考 tenyear/pkg/tenyear_wei/skills/juchui.lua（FreeKill community package, GPL-3.0）
-- 判断（待用户确认）：
--   * 连招（【杀】+武器牌）：你使用的上一张牌是【杀】，这一张是武器牌，在使用武器牌时触发；锁定发动；
--   * 「该【杀】结算中使用的武器特效数」＝那张【杀】的使用过程中你发动过的武器技能次数（触发类，如青龙刀、贯石斧、寒冰剑；
--     诸葛连弩、方天画戟这类不需要发动的不算）；
--   * 【南蛮入侵】的目标是那张【杀】仍存活的目标（不含你）；每次伤害改为 武器特效数+1 点。
local manwei = fk.CreateSkill {
  name = "tj119__manwei",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj119__manwei"] = "蛮威",
  [":tj119__manwei"] = "连招技，（【杀】+武器牌），你视为对此【杀】目标使用一张【南蛮入侵】，该【南蛮入侵】造成的伤害数为该【杀】结算中使用的武器特效数+1，若未造成伤害则你摸一张牌。",
  ["@@tj119__manwei"] = "蛮威 +武器牌",
}

local function isWeaponSkill(skill)
  local skel = skill and skill.getSkeleton and skill:getSkeleton()
  local equip = skel and skel.attached_equip
  local card = equip and Fk.all_card_types[equip]
  return card ~= nil and card.sub_type == Card.SubtypeWeapon
end

--- 某次用牌事件里 player 发动过的武器技能次数
local function weaponEffects(useEvent, player)
  local n = 0
  local events = useEvent:searchEvents(GameEvent.SkillEffect, 999, function(e)
    return e.data.who == player and isWeaponSkill(e.data.skill)
  end)
  n = #events
  return n
end

manwei:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not (target == player and player:hasSkill(manwei.name) and data.card.sub_type == Card.SubtypeWeapon) then return end
    local events = player.room.logic:getEventsByRule(GameEvent.UseCard, 2, function(e)
      return e.data.from == player
    end, nil, Player.HistoryGame)
    local prev = events[2]
    if prev and prev.data.card.trueName == "slash" and
      table.find(prev.data.tos, function(p) return p ~= player and not p.dead end) then
      event:setCostData(self, { prev = prev })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local prev = event:getCostData(self).prev
    local n = weaponEffects(prev, player) + 1
    local tos = table.filter(prev.data.tos, function(p) return p ~= player and not p.dead end)
    room:sortByAction(tos)
    local card = Fk:cloneCard("savage_assault")
    card.skillName = manwei.name
    local use = {
      from = player,
      tos = tos,
      card = card,
      extraUse = true,
      extra_data = { tj119__manwei_dmg = n },
    }
    room:useCard(use)
    if not player.dead and not (use.damageDealt and next(use.damageDealt)) then
      player:drawCards(1, manwei.name)
    end
  end,
})

manwei:addEffect(fk.DamageCaused, {
  can_refresh = function(self, event, target, player, data)
    if target == player and data.card and data.card.trueName == "savage_assault" then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return e and e.data.extra_data and e.data.extra_data.tj119__manwei_dmg ~= nil
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    local n = e.data.extra_data.tj119__manwei_dmg
    data:changeDamage(n - data.damage)
  end,
})

-- 连招进度提示（同十周年连招技的 "@@技能名 +下一段" 标记）：上一张牌满足第一段时亮起
manwei:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(manwei.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj119__manwei", (data.card.trueName == "slash") and 1 or 0)
  end,
})

manwei:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj119__manwei", 0)
end)

return manwei
