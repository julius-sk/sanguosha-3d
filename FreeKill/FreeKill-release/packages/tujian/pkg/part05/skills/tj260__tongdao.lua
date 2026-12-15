-- 朱佩兰 (tj260__zhupeilan) / 痛悼 (tj260__tongdao)
-- adapted from tenyear/pkg/tenyear_huicui/skills/tongdao.lua (FreeKill community package, GPL-3.0)

local tj260__tongdao = fk.CreateSkill {
  name = "tj260__tongdao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj260__tongdao"] = "痛悼",
  [":tj260__tongdao"] = "限定技，当你处于濒死状态时，你可以令一名角色的技能还原为游戏开始时的状态，然后你回复体力至与其相同。",

  ["#tj260__tongdao-choose"] = "痛悼：你可以令一名角色将技能还原为初始状态，你回复体力至与其相同",

}

tj260__tongdao:addEffect(fk.AskForPeaches, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj260__tongdao.name) and
      data.who == player and
      player:usedSkillTimes(tj260__tongdao.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj260__tongdao-choose",
      skill_name = tj260__tongdao.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local skills = to:getSkillNameList()
    skills = table.filter(skills, function(skill) return Fk.skills[skill] and Fk.skills[skill]:isPlayerSkill(player) end)
    if #skills > 0 then
      room:handleAddLoseSkills(to, "-"..table.concat(skills, "|-"), nil, false, true)
    end
    local lord_judge = room:isGameMode("role_mode") and to.role_shown and to.role == "lord"
    skills = Fk.generals[to.general]:getSkillNameList(lord_judge)
    if to.deputyGeneral ~= "" then
      table.insertTableIfNeed(skills, Fk.generals[to.deputyGeneral]:getSkillNameList(lord_judge))
    end
    local skill
    if #skills > 0 then
      for _, skill_name in ipairs(skills) do
        skill = Fk.skills[skill_name]
        if skill:hasTag(Skill.Quest) then
          room:setPlayerMark(to, MarkEnum.QuestSkillPreName .. skill_name, 0)
        end
        if skill:hasTag(Skill.Switch) then
          room:setPlayerMark(to, MarkEnum.SwithSkillPreName .. skill_name, fk.SwitchYang)
        end
        to:setSkillUseHistory(skill_name, 0, Player.HistoryPhase)
        to:setSkillUseHistory(skill_name, 0, Player.HistoryTurn)
        to:setSkillUseHistory(skill_name, 0, Player.HistoryRound)
        to:setSkillUseHistory(skill_name, 0, Player.HistoryGame)
      end
      room:handleAddLoseSkills(to, table.concat(skills, "|"), nil, false, true)
    end
    if not (player.dead or target.dead) and player:isWounded() and player.hp < to.hp then
      room:recover {
        who = player,
        num = to.hp - player.hp,
        recoverBy = player,
        skillName = tj260__tongdao.name,
      }
    end
  end,
})

-- AI：手里有【桃】/【酒】就先自救、留着限定技；否则选体力最高的角色（回复最多），同等体力优先队友
--     （还原队友技能会重置其限定技次数）。
tj260__tongdao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    if table.find(player:getCardIds("h"), function(id)
      local name = Fk:getCardById(id).trueName
      return name == "peach" or name == "analeptic"
    end) then
      return {}, 0
    end
    local best, best_s
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p ~= player and p.hp > 0 then
        local s = p.hp + (ai:isFriend(p) and 0.5 or 0)
        if not best_s or s > best_s then best, best_s = p, s end
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj260__tongdao
