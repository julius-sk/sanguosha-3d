
local qimou = fk.CreateSkill{
  name = "ty_m__qimou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["ty_m__qimou"] = "奇谋",
  [":ty_m__qimou"] = "限定技，出牌阶段，你可以失去任意点体力，然后直到回合结束：你计算与其他角色的距离-X，你可以多使用X张【杀】"..
  "（X为你以此法失去的体力值），且你因【杀】造成伤害发动〖狂骨〗时，可以多摸一张牌。",

  ["@ty_m__qimou-turn"] = "奇谋",
  ["#ty_m__qimou"] = "奇谋：失去任意点体力，本回合与其他角色减等量距离，可多出等量张【杀】",

  ["$ty_m__qimou1"] = "",
  ["$ty_m__qimou2"] = "",
}

qimou:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty_m__qimou",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = player.hp,
    }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(qimou.name, Player.HistoryGame) == 0 and player.hp > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local tolose = self.interaction.data
    room:loseHp(player, tolose, qimou.name)
    if player.dead then return end
    room:addPlayerMark(player, "@ty_m__qimou-turn", tolose)
  end,
})

qimou:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return player:getMark("@ty_m__qimou-turn")
    end
  end,
})

qimou:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@ty_m__qimou-turn")
  end,
})

return qimou