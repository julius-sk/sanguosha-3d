
local chiyuan = fk.CreateSkill {
  name = "chiyuan",
}

Fk:loadTranslationTable{
  ["chiyuan"] = "驰援",
  [":chiyuan"] = "出牌阶段限一次，你可以交给一名体力值小于你的角色一张牌，视为对攻击范围内包含其的一名其他角色使用普通【杀】。"..
  "若此【杀】造成了伤害，其回复1点体力，否则目标角色各视为对你使用普通【杀】。",

  ["#chiyuan"] = "驰援：交给一名角色一张牌，视为对攻击范围内包含其的一名角色使用【杀】",
  ["#chiyuan-slash"] = "驰援：视为对其中一名角色使用【杀】，若造成伤害则 %dest 回复1点体力，否则目标视为对你使用【杀】",

  ["$chiyuan1"] = "",
  ["$chiyuan2"] = "",
}

chiyuan:addEffect("active", {
  anim_type = "support",
  prompt = "#chiyuan",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(chiyuan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:obtainCard(target, effect.cards, false, fk.ReasonGive, player, chiyuan.name)
    if player.dead or target.dead then return end
    local targets = table.filter(room:getOtherPlayers(player), function(p)
      return target:inMyAttackRange(p) and not player:isProhibited(p, Fk:cloneCard("slash", nil, nil, chiyuan.name))
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#chiyuan-slash::"..target.id,
      skill_name = chiyuan.name,
      cancelable = false,
    })[1]
    local use = room:useVirtualCard("slash", nil, player, to, chiyuan.name, true)
    if use then
      if use.damageDealt then
        if not target.dead then
          room:recover{
            who = target,
            num = 1,
            recoverBy = player,
            skillName = chiyuan.name,
          }
        end
      else
        for _, p in ipairs(use.tos) do
          if player.dead then return end
          if not p.dead then
            room:useVirtualCard("slash", nil, p, player, chiyuan.name, true)
          end
        end
      end
    end
  end,
})

return chiyuan
