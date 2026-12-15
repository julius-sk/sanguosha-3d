
local zhanhuo = fk.CreateSkill {
  name = "ofl__zhanhuo",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__zhanhuo"] = "绽火",
  [":ofl__zhanhuo"] = "限定技，出牌阶段，你可以移去所有“军略”，对至多等量名角色各造成1点火焰伤害，并令其弃置装备区所有牌。",

  ["#ofl__zhanhuo"] = "绽火：移去所有“军略”，对至多等量名角色各造成1点火焰伤害并令其弃置所有装备",

  ["$ofl__zhanhuo1"] = "江东之火，绽于乱世。",
  ["$ofl__zhanhuo2"] = "江水照炎火，东吴绽光彩。",
}

zhanhuo:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__zhanhuo",
  min_target_num = 1,
  max_target_num = function(self, player)
    return player:getMark("@junlue")
  end,
  card_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(zhanhuo.name, Player.HistoryGame) == 0 and player:getMark("@junlue") > 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected < player:getMark("@junlue")
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "@junlue", 0)
    room:sortByAction(effect.tos)
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        room:damage {
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = zhanhuo.name,
        }
        p:throwAllCards("e", zhanhuo.name)
      end
    end
    for _, p in ipairs(effect.tos) do
      p:throwAllCards("e", zhanhuo.name)
    end
  end,
})

return zhanhuo
