-- General: 鲁肃 (tj376__lusu) / Skill: 盟势 (tj376__mengshi)
-- adapted from ol/pkg/ol_mou/skills/mengshi.lua (GPL-3.0)
local tj376__mengshi = fk.CreateSkill {
  name = "tj376__mengshi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["tj376__mengshi"] = "盟势",
  [":tj376__mengshi"] = "限定技，结束阶段，你可以选择两名其他角色并失去X点体力（X为这两名角色体力值之差），令这两名角色交换体力值。若如此做，每回合结束时，你摸一张牌并回复1点体力，直到其中一名角色死亡。",

  ["#tj376__mengshi-choose"] = "盟势：选择两名体力不同角色交换体力值，你失去其体力值之差的体力",
  ["@@tj376__mengshi"] = "盟势",
  ["@@tj376__mengshi-target"] = "盟势目标",

}

tj376__mengshi:addAuxActiveSkill("tj376__mengshi_select", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected > 0 and to_select.hp == selected[1].hp then
      return false
    end
    return #selected < 2 and to_select ~= player
  end,
})

tj376__mengshi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj376__mengshi.name) and player.phase == Player.Finish and
        player:usedEffectTimes(self.name, Player.HistoryGame) == 0 and
        #player.room:getOtherPlayers(player, false) > 1 and player.hp > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(
      player,
      {
        skill_name = "tj376__mengshi_select",
        prompt = "#tj376__mengshi-choose",
      }
    )
    if success and dat and #(dat.targets or {}) == 2 then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    room:setPlayerMark(player, "@@tj376__mengshi", tos)
    room:setPlayerMark(tos[1], "@@tj376__mengshi-target", tos[2])
    room:setPlayerMark(tos[2], "@@tj376__mengshi-target", tos[1])
    local n = tos[1].hp - tos[2].hp
    if n == 0 then return end
    local from, to
    if tos[1].hp > tos[2].hp then
      from = tos[1]
      to = tos[2]
    else
      n = -n
      from = tos[2]
      to = tos[1]
    end
    room:loseHp(player, n, tj376__mengshi.name)
    if not from.dead then
      room:loseHp(from, n, tj376__mengshi.name)
    end
    if not to.dead and to:isWounded() then
      room:recover {
        who = to,
        num = n,
        recoverBy = player,
        skillName = tj376__mengshi.name,
      }
    end
  end,
})

tj376__mengshi:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@@tj376__mengshi") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(tj376__mengshi.name)
    room:notifySkillInvoked(player, self.name, "support")
    player:drawCards(1, tj376__mengshi.name)
    if not player.dead then
      room:recover {
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj376__mengshi.name,
      }
    end
  end,
})

tj376__mengshi:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return table.contains(player:getTableMark("@@tj376__mengshi"), target)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj376__mengshi", 0)
    for _, p in ipairs(player.room.alive_players) do
      if p:getMark("@@tj376__mengshi-target") == player then
        player.room:setPlayerMark(p, "@@tj376__mengshi-target", 0)
      end
    end
  end,
})

-- AI（结束阶段选两名角色）：推演「自己失去 X、体力多者失去 X、体力少者回复 X」的收益，另加之后每回合摸牌回血的长期收益（按 300 计）；
-- 失去 X 后自己体力至少剩 1 才考虑。取收益最高且为正的一对。
tj376__mengshi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj376__mengshi_select" then return nil end
    local player = ai.player
    local targets = ai:getEnabledTargets()
    local best, best_val = nil, 0
    for i = 1, #targets do
      for j = i + 1, #targets do
        local a, b = targets[i], targets[j]
        if a.hp ~= b.hp then
          local high, low = a.hp > b.hp and a or b, a.hp > b.hp and b or a
          local x = high.hp - low.hp
          if player.hp - x >= 1 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:loseHp(player, x, self.skill_name)
              logic:loseHp(high, x, self.skill_name)
              logic:recover { who = low, num = x, recoverBy = player, skillName = self.skill_name }
            end) + 300
            if v > best_val then best, best_val = { {}, { a, b } }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return tj376__mengshi
