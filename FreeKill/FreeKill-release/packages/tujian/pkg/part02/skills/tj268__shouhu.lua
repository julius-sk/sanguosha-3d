-- General: 凌烈 (tj268__linglie) / Skill: 狩虎 (tj268__shouhu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shouhu.lua (FreeKill community package, GPL-3.0)
local tj268__shouhu = fk.CreateSkill {
  name = "tj268__shouhu",
}

Fk:loadTranslationTable {
  ["tj268__shouhu"] = "狩虎",
  [":tj268__shouhu"] = "出牌阶段限一次，你可以视为使用一张无次数限制的【杀】，此牌结算结束后，你计算与目标角色距离+1，若其因此进入濒死状态，你摸体力上限张牌，且以此法获得的牌无次数限制。出牌阶段，当一名角色进入你的攻击范围内时，此技能视为未发动过。",

  ["#tj268__shouhu"] = "狩虎：视为使用一张【杀】，结算后本回合你计算与其距离+1",
  ["@tj268__shouhu-turn-noclear"] = "狩虎",
  ["@@tj268__shouhu_buff-inhand"] = "狩虎",

}

tj268__shouhu:addEffect("viewas", {
  prompt = "#tj268__shouhu",
  pattern = "slash",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local c = Fk:cloneCard("slash")
    c.skillName = tj268__shouhu.name
    return c
  end,
  before_use = function(self, player, use)
    use.extraUse = true
    use.extra_data = use.extra_data or {}
    use.extra_data.shouhuUser = player

    local room = player.room
    local targetsInAttackRange = table.filter(room.alive_players, function(p)
      return player:inMyAttackRange(p)
    end)

    if player:getMark("tj268__shouhu_targets-phase") == 0 then
      room:setPlayerMark(player, "tj268__shouhu_targets-phase", targetsInAttackRange)
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(tj268__shouhu.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = Util.FalseFunc,
})

tj268__shouhu:addEffect(fk.EnterDying, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not (data.damage and data.damage.card and player:isAlive()) then
      return false
    end
    local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    return use and player == (use.data.extra_data or {}).shouhuUser
  end,
  on_use = function(self, event, target, player, data)
    player.room:drawCards(player, player.maxHp, tj268__shouhu.name, "top", "@@tj268__shouhu_buff-inhand")
  end,
})

tj268__shouhu:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return data.card:getMark("@@tj268__shouhu_buff-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

tj268__shouhu:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  mute = true,
  priority = 2,
  can_trigger = function(self, event, target, player, data)
    return player == (data.extra_data or {}).shouhuUser and player:hasSkill(tj268__shouhu.name) and target == player
  end,
  on_use = function(self, event, target, player, data)
    local tos = data.tos

    local room = player.room
    for _, to in ipairs(tos) do
      if to:isAlive() then
        room:addPlayerMark(to, "@tj268__shouhu-turn-noclear")
        local shouhuMapper = to:getTableMark("tj268__shouhu_mapper-turn-noclear")
        shouhuMapper[player] = (shouhuMapper[player] or 0) + 1
        room:setPlayerMark(to, "tj268__shouhu_mapper-turn-noclear", shouhuMapper)

        local targetsInAttackRange = table.filter(room.alive_players, function(p)
          return player:inMyAttackRange(p)
        end)
        room:setPlayerMark(player, "tj268__shouhu_targets-phase", targetsInAttackRange)
      end
    end
  end,
})

tj268__shouhu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and (table.contains(card.skillNames, tj268__shouhu.name) or card:getMark("@@tj268__shouhu_buff-inhand") > 0)
  end,
})

tj268__shouhu:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return
        player:getMark("tj268__shouhu_targets-phase") ~= 0 and
        table.find(data, function(move)
          return
              (
                move.to == player and
                move.toArea == Card.PlayerEquip
              ) or
              (
                move.from == player and
                not not table.find(move.moveInfo, function(info)
                  return info.fromArea == Card.PlayerEquip
                end)
              )
        end)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local targetsInAttackRange = table.filter(room.alive_players, function(p)
      return player:inMyAttackRange(p)
    end)

    local preTargets = player:getTableMark("tj268__shouhu_targets-phase")
    if table.find(targetsInAttackRange, function(p) return not table.contains(preTargets, p) end) then
      player:clearSkillHistory(tj268__shouhu.name)
    end

    room:setPlayerMark(player, "tj268__shouhu_targets-phase", targetsInAttackRange)
  end,
})

tj268__shouhu:addEffect("distance", {
  correct_func = function(self, from, to)
    local record = to:getTableMark("tj268__shouhu_mapper-turn-noclear")[from]
    if record then
      return record
    end
  end,
})

-- AI：出牌阶段视为出杀，挑收益最高的目标（不用牌，所以收益为正就用）。
tj268__shouhu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local card = Fk:cloneCard("slash")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if best then return { {}, { best } }, best_val end
  end,
})

return tj268__shouhu
