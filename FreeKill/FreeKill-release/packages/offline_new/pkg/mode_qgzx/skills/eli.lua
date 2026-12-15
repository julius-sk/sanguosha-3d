
local eli = fk.CreateSkill({
  name = "ofl_qg__eli",
  tags = { Skill.Compulsory },
  related_skills = { "wansha" },
})

Fk:loadTranslationTable{
  ["ofl_qg__eli"] = "恶力",
  [":ofl_qg__eli"] = "锁定技，你每回合第一次对敌方角色造成伤害时，你进行一次判定，若结果为红色，此伤害+1；若结果为黑色，你获得〖完杀〗直到回合结束。",
}

eli:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(eli.name) and
      player:isEnemy(data.to) and player:usedSkillTimes(eli.name, Player.HistoryTurn) == 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = eli.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    if judge.card then
      if judge.card.color == Card.Red then
        data:changeDamage(1)
      elseif judge.card.color == Card.Black and not player.dead then
        room:handleAddLoseSkills(player, "wansha")
        room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
          room:handleAddLoseSkills(player, "-wansha")
        end)
      end
    end
  end,
})

return eli
