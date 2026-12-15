local zuoyou = fk.CreateSkill {
  name = "ofl__zuoyou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ofl__zuoyou"] = "佐佑",
  [":ofl__zuoyou"] = "转换技，出牌阶段限一次，阳：你可以受到1点无来源伤害，令一名角色获得1点护甲；" ..
  "阴：你可以失去1点护甲，对一名角色造成1点伤害。",

  ["#ofl__zuoyou-yang"] = "佐佑：受到1点伤害，令一名角色获得1点护甲",
  ["#ofl__zuoyou-yin"] = "佐佑：失去1点护甲，对一名角色造成1点伤害",

  ["$ofl__zuoyou1"] = "",
  ["$ofl__zuoyou2"] = "",
}

zuoyou:addEffect("active", {
  anim_type = "switch",
  card_num = 0,
  target_num = 1,
  prompt = function(self, player)
    return "#ofl__zuoyou-"..player:getSwitchSkillState(zuoyou.name, false, true)
  end,
  can_use = function(self, player)
    if player:usedSkillTimes(zuoyou.name, Player.HistoryPhase) == 0 then
      if player:getSwitchSkillState(zuoyou.name) == fk.SwitchYang then
        return true
      else
        return player.shield > 0
      end
    end
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if player:getSwitchSkillState(zuoyou.name, true) == fk.SwitchYang then
      room:damage{
        to = player,
        damage = 1,
        skillName = zuoyou.name,
      }
      if not target.dead then
        room:changeShield(target, 1)
      end
    else
      room:changeShield(player, -1)
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          skillName = zuoyou.name,
        }
      end
    end
  end,
})

return zuoyou
