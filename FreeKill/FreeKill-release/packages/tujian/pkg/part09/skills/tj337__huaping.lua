-- General: 来莺儿 (tj337__laiyinger) / Skill: 化萍
-- adapted from tenyear/pkg/tenyear_huicui/skills/huaping.lua
local huaping = fk.CreateSkill {
  name = "tj337__huaping",
  tags = { Skill.Limited },
  related_skills = { "tj337__shawu" },
}

Fk:loadTranslationTable{
  ["tj337__huaping"] = "化萍",
  [":tj337__huaping"] = "限定技，当其他角色死亡时，你可以获得该角色的所有武将技能，然后你失去技能“绡舞”，移去所有“沙”标记并摸等量的牌；当你死亡时，你可以令一名其他角色获得技能“沙舞”和你的所有“沙”标记。",

  ["#tj337__huaping-invoke"] = "化萍：是否获得 %dest 的所有技能，然后失去“绡舞”？",
  ["#tj337__huaping-choose"] = "化萍：你可以令一名角色获得“沙舞”",

}

huaping:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:usedSkillTimes(huaping.name, Player.HistoryGame) == 0 then
      if target == player then
        return player:hasSkill(huaping.name, false, true) and #player.room:getOtherPlayers(player, false) > 0
      else
        return player:hasSkill(huaping.name)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player == target then
      local to = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        prompt = "#tj337__huaping-choose",
        skill_name = huaping.name,
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    elseif room:askToSkillInvoke(player, {
        skill_name = huaping.name,
        prompt = "#tj337__huaping-invoke::"..target.id,
      }) then
        event:setCostData(self, {tos = {target}})
        return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player == target then
      local to = event:getCostData(self).tos[1]
      room:handleAddLoseSkills(to, "tj337__shawu")
      room:setPlayerMark(to, "@tj337__xiaowu_sand", player:getMark("@tj337__xiaowu_sand"))
    else
      local skills = table.filter(target:getSkillNameList(), function (s)
        if not player:hasSkill(s, true) then
          local skill = Fk.skills[s]
          if skill:hasTag(Skill.AttachedKingdom) then
            return table.contains(skill:getSkeleton().attached_kingdom, player.kingdom)
          else
            return true
          end
        end
      end)
      if #skills > 0 then
        room:handleAddLoseSkills(player, table.concat(skills, "|"))
        if player.dead then return end
      end
      local x = player:getMark("@tj337__xiaowu_sand")
      room:handleAddLoseSkills(player, "-tj337__xiaowu")
      room:setPlayerMark(player, "@tj337__xiaowu_sand", 0)
      if x > 0 then
        player:drawCards(x, huaping.name)
      end
    end
  end,
})

-- AI: 他人死亡时总获得其技能；自己死亡时把“沙舞”交给体力最多的友方
huaping:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
huaping:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, id in ipairs(ai.data[4].targets or {}) do
      local p = ai.room:getPlayerById(id)
      if p and p ~= ai.player and ai:isFriend(p) and (not best or p.hp > best.hp) then best = p end
    end
    if best then return { best }, 100 end
    return {}, 0
  end,
})

return huaping
