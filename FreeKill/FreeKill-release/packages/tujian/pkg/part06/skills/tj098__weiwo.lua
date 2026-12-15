-- General: tj098__moguanyu (魔关羽)  Skill: tj098__weiwo (唯我)
-- adapted from sxrm/pride/skills/weiwo.lua
local weiwo = fk.CreateSkill {
  name = "tj098__weiwo",
  tags = { Skill.Limited },
  related_skills = { "tj098__rende", "tj098__qingnang", "tj098__longyin", "tj098__wushen" },
}

Fk:loadTranslationTable{
  ["tj098__weiwo"] = "唯我",
  [":tj098__weiwo"] = "限定技，结束阶段，你可以令至多三名其他角色各获得“仁德”“青囊”“龙吟”中的一个不同技能，这些技能仅能对你发动；然后你获得“武神”。",

  ["#tj098__weiwo-choose"] = "唯我：你可以选择其中一名角色，令其获得左侧所示技能",
}

weiwo:addAuxActiveSkill("#tj098__weiwo_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self)
    return UI.ComboBox { choices = self.choices }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return to_select ~= player and not table.contains(self.exceptTargets or {}, to_select.id)
  end,
})

weiwo:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weiwo.name) and
      player.phase == Player.Finish and
      player:usedSkillTimes(weiwo.name, Player.HistoryGame) == 0 and
      table.find(player.room.alive_players, function(p) return p ~= player end)
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "#tj098__weiwo_active",
      prompt = "#tj098__weiwo-choose",
      extra_data = { choices = { "tj098__rende", "tj098__qingnang", "tj098__longyin" } },
    })

    if success and dat and dat.interaction and #(dat.targets or {}) == 1 then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "tj098__rende", "tj098__qingnang", "tj098__longyin" }
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice

    local exceptTargets = { to }
    if not to:hasSkill(choice, true) then
      room:setPlayerMark(to, "tj098__weiwo_owner_" .. choice, player.id)
      room:handleAddLoseSkills(to, choice)
    end
    table.removeOne(choices, choice)

    while #choices > 0 do
      local success, dat = player.room:askToUseActiveSkill(player, {
        skill_name = "#tj098__weiwo_active",
        prompt = "#tj098__weiwo-choose",
        extra_data = { choices = choices, exceptTargets = table.map(exceptTargets, Util.IdMapper) },
      })

      if success and dat and dat.interaction and #(dat.targets or {}) == 1 then
        to = dat.targets[1]
        choice = dat.interaction
        room:doIndicate(player, { to })
        if not to:hasSkill(choice, true) then
          table.insertIfNeed(exceptTargets, to)
          room:setPlayerMark(to, "tj098__weiwo_owner_" .. choice, player.id)
          room:handleAddLoseSkills(to, choice)
        end
        table.removeOne(choices, choice)
      else
        break
      end
    end

    room:handleAddLoseSkills(player, "tj098__wushen")
  end,
})

-- AI (batch3): hand the skills to friends (仁德 to the friend with most hand cards); with no friend left, to anyone
-- (the skills only work towards 魔关羽, so an enemy simply won't use them).
weiwo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "#tj098__weiwo_active" then return nil end
    local extra = ai.data[4] or {}
    local choices = extra.choices or {}
    if #choices == 0 then return nil end
    local except = extra.exceptTargets or {}
    local cands = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p)
      return not table.contains(except, p.id)
    end)
    local friends = table.filter(cands, function(p) return ai:isFriend(p) end)
    if #friends > 0 then cands = friends end
    if #cands == 0 then return nil end
    table.sort(cands, function(a, b) return a:getHandcardNum() > b:getHandcardNum() end)
    local choice = table.contains(choices, "tj098__rende") and "tj098__rende" or choices[1]
    return { {}, { cands[1] }, choice }, 1
  end,
})

return weiwo
