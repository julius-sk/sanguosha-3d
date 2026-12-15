-- General: 诸葛恪 (tj229__zhugeke) / Skill: 黩武 (tj229__duwu)
-- adapted from ol/pkg/xinghe/skills/duwu.lua (FreeKill community package, GPL-3.0)
local duwu = fk.CreateSkill{
  name = "tj229__duwu",
}

Fk:loadTranslationTable{
  ["tj229__duwu"] = "黩武",
  [":tj229__duwu"] = "出牌阶段，你可以弃置X张牌，对你攻击范围内的一名其他角色造成1点伤害（X为该角色的体力值）。若其因此进入濒死状态，你获得1点护甲其脱离濒死状态后，本回合此技能失效。",

  ["#tj229__duwu"] = "黩武：弃置一名角色体力值张数的牌，对其造成1点伤害",

}

duwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj229__duwu",
  target_num = 1,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select)
    return not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and to_select.hp > 0 and
      to_select.hp == #selected_cards and player:inMyAttackRange(to_select, nil, selected_cards)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:throwCard(effect.cards, duwu.name, player, player)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = duwu.name,
      }
    end
  end,
})

duwu:addEffect(fk.AfterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.tj229__duwu and data.extra_data.tj229__duwu == player and
      not target.dead and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:invalidateSkill(player, duwu.name, "-turn")
  end,
})

duwu:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.damage and data.damage.skillName == duwu.name and data.damage.from == player and
      not player.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj229__duwu = player
    player.room:changeShield(player, 1)
  end,
})

-- AI (batch3): discard hp-many cheapest cards to damage an enemy in range with hp <= 2, when the damage is worth it.
duwu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      local n = p.hp
      if ai:isEnemy(p) and n >= 1 and n <= 2 and n <= #cards then
        local pick = table.slice(cards, 1, n + 1)
        for _, id in ipairs(pick) do ai:selectCard(id, true) end
        if table.contains(ai:getEnabledTargets(), p) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:damage { from = player, to = p, damage = 1, skillName = self.skill_name }
          end) - 60 * n
          if v > best_val then best, best_val = { pick, { p } }, v end
        end
        for i = #pick, 1, -1 do ai:selectCard(pick[i], false) end
      end
    end
    return best, best_val
  end,
})

return duwu
