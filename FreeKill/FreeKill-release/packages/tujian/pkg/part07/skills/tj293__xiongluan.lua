-- General: 张绣 (tj293__zhangxiu) / Skill: 雄乱 (tj293__xiongluan)
-- adapted from shzl/pkg/thunder/skills/xiongluan.lua (FreeKill community package, GPL-3.0)
local tj293__xiongluan = fk.CreateSkill {
  name = "tj293__xiongluan",
  tags = {Skill.Limited},
}

Fk:loadTranslationTable{
  ["tj293__xiongluan"] = "雄乱",
  [":tj293__xiongluan"] = "限定技，出牌阶段，你可以废除你所有未被废除的判定栏和装备栏并选择一名其他角色。本回合你对该角色使用牌无距离和次数限制，其不能使用或打出手牌。",

  ["#tj293__xiongluan"] = "雄乱：废除装备区和判定区，选择一名角色，本回合对其使用牌无距离次数限制且其不能使用打出手牌！",
  ["@@tj293__xiongluan-turn"] = "雄乱",

}

tj293__xiongluan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj293__xiongluan",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj293__xiongluan.name, Player.HistoryGame) == 0 and
    (#player:getAvailableEquipSlots() > 0 or not table.contains(player.sealedSlots, Player.JudgeSlot))
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local eqipSlots = player:getAvailableEquipSlots()
    if not table.contains(player.sealedSlots, Player.JudgeSlot) then
      table.insert(eqipSlots, Player.JudgeSlot)
    end
    room:abortPlayerArea(player, eqipSlots)
    if target.dead or player.dead then return end
    room:addPlayerMark(target, "@@tj293__xiongluan-turn")
    room:addTableMarkIfNeed(player, "tj293__xiongluan_target-turn", target.id)
  end,
})
tj293__xiongluan:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("@@tj293__xiongluan-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    if player:getMark("@@tj293__xiongluan-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
})
tj293__xiongluan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("tj293__xiongluan_target-turn"), to.id)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("tj293__xiongluan_target-turn"), to.id)
  end,
})

-- 限定技：手里的【杀】/伤害锦囊足够打死某个敌人时才发动（废掉的装备越少越好）
tj293__xiongluan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 10,
  think = function(self, ai)
    local player = ai.player
    local dmg = #table.filter(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" or c.trueName == "duel" or c.trueName == "fire_attack"
    end)
    if dmg < 2 or #player:getCardIds("e") > 2 then return nil, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p.hp + (#p:getEquipments(Card.SubtypeArmor) > 0 and 1 or 0) <= dmg and
        (not best or p.hp < best.hp) then
        best = p
      end
    end
    if not best then return nil, 0 end
    return { {}, { best } }, 300
  end,
})

return tj293__xiongluan
