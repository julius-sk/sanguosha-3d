
local linchao = fk.CreateSkill {
  name = "linchao",
  tags = { Skill.Limited },
  related_skills = { "nvdi" },
}

Fk:loadTranslationTable{
  ["linchao"] = "临朝",
  [":linchao"] = "限定技，一号位阵亡前，你可以获得其身份牌和〖女帝〗，回复所有体力并结束当前回合，然后你执行一个额外回合。",

  ["#linchao-invoke"] = "临朝：是否获得一号位身份牌，执行一个额外回合？",
}

linchao:addEffect(fk.BeforeGameOverJudge, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target.seat == 1 and player:usedSkillTimes(linchao.name, Player.HistoryGame) == 0 then
      if target == player then
        return player:hasSkill(linchao.name, false, true)
      else
        return player:hasSkill(linchao.name)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = linchao.name,
      prompt = "#linchao-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target ~= player then
      room:changeRole(player, target.role)
      if target.role_shown then
        room:setPlayerProperty(player, "role_shown", true)
      end
    end
    room:endTurn()
    room:handleAddLoseSkills(player, "nvdi")
    if player:isWounded() then
      room:recover{
        who = player,
        num = player:getLostHp(),
        recoverBy = player,
        skillName = linchao.name,
      }
    end
    player:gainAnExtraTurn(true, linchao.name)
  end,
})

return linchao
