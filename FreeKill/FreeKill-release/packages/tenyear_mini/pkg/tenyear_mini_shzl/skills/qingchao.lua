
local qingchao = fk.CreateSkill {
  name = "qingchao",
}

Fk:loadTranslationTable{
  ["qingchao"] = "倾巢",
  [":qingchao"] = "出牌阶段限一次，若你的手牌数小于2，你可以对一名角色造成1点伤害。",

  ["#qingchao"] = "倾巢：对一名角色造成1点伤害",
}

qingchao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#qingchao",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(qingchao.name, Player.HistoryPhase) == 0 and
      player:getHandcardNum() < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    room:damage{
      from = effect.from,
      to = effect.tos[1],
      damage = 1,
      skillName = qingchao.name,
    }
  end,
})

return qingchao
