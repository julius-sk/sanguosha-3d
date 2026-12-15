-- General: 谋刘禅 (tj111__mouliuchan)
-- Skill: 延祚 (tj111__yanzuo)
-- adapted from overseas/pkg/overseas_if/skills/yanzuo.lua (GPL-3.0)
local yanzuo = fk.CreateSkill {
  name = "tj111__yanzuo",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj111__yanzuo"] = "延祚",
  [":tj111__yanzuo"] = "主公技，锁定技，每回合限两次，其他蜀势力角色于“任贤”回合内造成伤害后，你摸两张牌。",
}

yanzuo:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(yanzuo.name) and target and target.kingdom == "shu" and
      player:usedSkillTimes(yanzuo.name, Player.HistoryTurn) < 2 then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      return turn_event and turn_event.data.who == target and turn_event.data.reason == "tj111__renxian"
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(2, yanzuo.name)
  end,
})

return yanzuo
