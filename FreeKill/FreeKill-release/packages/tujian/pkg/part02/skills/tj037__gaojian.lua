-- General: 谋程昱 (tj037__mouchengyu) / Skill: 告谏 (tj037__gaojian)
-- adapted from tenyear/pkg/tenyear_mou/skills/gaojian.lua (FreeKill community package, GPL-3.0)
local tj037__gaojian = fk.CreateSkill {
  name = "tj037__gaojian",
}

Fk:loadTranslationTable{
  ["tj037__gaojian"] = "告谏",
  [":tj037__gaojian"] = "出牌阶段限一次，你可以令一名角色亮出牌堆顶一张牌，若为伤害牌，其受到X点火焰伤害；若不为伤害牌，其选择一项：1.获得此牌并重复此流程（重复次数不超过存活角色数）；2.其攻击范围-X直到其回合结束（X为因此亮出的牌数）。",

  ["#tj037__gaojian"] = "告谏：选择一名角色，其亮出牌堆顶牌",
  ["tj037__gaojian_gain"] = "获得亮出的牌",
  ["tj037__gaojian_debuff"] = "减少攻击范围",
  ["@tj037__gaojian"] = "告谏",

}

tj037__gaojian:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj037__gaojian",
  card_num = 0,
  target_num = 1,
  max_phase_use_time = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local x = 0
    local ids = room:getNCards(1)
    while x < #room.alive_players do
      x = x + 1
      room:turnOverCardsFromDrawPile(target, ids, tj037__gaojian.name)
      if Fk:getCardById(ids[1]).is_damage_card then
        room:damage {
          from = player,
          to = target,
          damage = x,
          damageType = fk.FireDamage
        }
        break
      else
        local choice = room:askToChoice(target, {
          choices = { "tj037__gaojian_gain", "tj037__gaojian_debuff" },
          skill_name = tj037__gaojian.name,
        })
        if choice == "tj037__gaojian_gain" then
          room:obtainCard(target, ids, true, fk.ReasonJustMove, target, tj037__gaojian.name)
          ids = room:getNCards(1)
        else
          room:setPlayerMark(target, "@tj037__gaojian", target:getMark("@tj037__gaojian") - x)
          break
        end
      end
    end
    room:cleanProcessingArea(ids, tj037__gaojian.name)
  end,
})

tj037__gaojian:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@tj037__gaojian") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj037__gaojian", 0)
  end,
})

tj037__gaojian:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj037__gaojian")
  end,
})

-- AI：对敌人发动（按 1 点火焰伤害的收益挑人）；被告谏时，体力够扛下一次 X+1 点伤害才继续拿牌，否则减攻击范围。
tj037__gaojian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:damage { from = ai.player, to = p, damage = 1, damageType = fk.FireDamage, skillName = self.skill_name }
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { {}, { best } }, best_val / 3 end
  end,
})
tj037__gaojian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect, true)
    local key = e and e.id or -1
    local rec = ai.tj037_gaojian
    if not rec or rec.key ~= key then rec = { key = key, n = 0 } ai.tj037_gaojian = rec end
    rec.n = rec.n + 1   -- 本次是第 n 张亮出的牌；继续拿牌的话下一张若是伤害牌受 n+1 点伤害
    if ai.player.hp + ai.player.shield >= rec.n + 2 then
      return { "tj037__gaojian_gain" }, 1
    end
    return { "tj037__gaojian_debuff" }, 1
  end,
})

return tj037__gaojian
