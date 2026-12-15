-- General: 界刘禅 (tj112__jieliuchan) / Skill: 思蜀
-- adapted from ol/pkg/ol_ex/skills/sishu.lua (GPL-3.0)

local sishu = fk.CreateSkill {
  name = "tj112__sishu",
}

Fk:loadTranslationTable {
  ["tj112__sishu"] = "思蜀",
  [":tj112__sishu"] = "出牌阶段开始时，你可以选择一名角色，其于本局【乐不思蜀】的判定结果反转。",

  ["#tj112__sishu-choose"] = "思蜀：选择一名角色，令其本局游戏【乐不思蜀】的判定结果反转",
  ["@@tj112__sishu_effect"] = "思蜀",
}

sishu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sishu.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj112__sishu-choose",
      skill_name = sishu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:setPlayerMark(to, "@@tj112__sishu_effect", 1 - to:getMark("@@tj112__sishu_effect"))
  end,
})


sishu:addEffect(fk.StartJudge, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@@tj112__sishu_effect") > 0 and target == player and data.reason == "indulgence"
  end,
  on_refresh = function(self, event, target, player, data)
    data:reversePattern()
  end,
})

-- AI：判定区有【乐不思蜀】且还没反转的队友（含自己）→ 反转；已被反转、判定区有【乐不思蜀】的敌人 → 反转回来；否则不发动。
sishu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p:hasDelayedTrick("indulgence") then
        local flipped = p:getMark("@@tj112__sishu_effect") > 0
        if (ai:isFriend(p) and not flipped) or (ai:isEnemy(p) and flipped) then return { p }, 1 end
      end
    end
    return {}, 0
  end,
})

return sishu