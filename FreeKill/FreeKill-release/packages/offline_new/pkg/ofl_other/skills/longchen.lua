local longchen = fk.CreateSkill {
  name = "longchen",
}

Fk:loadTranslationTable{
  ["longchen"] = "龙谶",
  [":longchen"] = "出牌阶段限一次，你可以选择一项：1.对一名角色造成1点雷电伤害；2.令一名角色摸一张牌并回复1点体力。" ..
  "在执行效果前，有以下概率执行对应效果：50%，执行所选效果两次；25%，执行所选效果并获得一枚“龙怒”；25%，不执行所选效果并获得两枚“龙怒”。",

  ["#longchen"] = "龙谶：你可对一名角色造成雷伤或令其摸牌回血，执行选项前分概率执行额外效果",
  ["lonchen_damage"] = "对一名角色造成1点雷电伤害",
  ["longchen_support"] = "令一名角色摸一张牌并回复1点体力",
  ["@longchen_longnu"] = "龙怒",
}

longchen:addEffect("active", {
  prompt = "#longchen",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(longchen.name, Player.HistoryPhase) == 0
  end,
  interaction = function(self, player)
    return UI.ComboBox { choices = { "lonchen_damage", "longchen_support" } }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = longchen.name
    local choice = self.interaction.data
    local from = effect.from
    local to = effect.tos[1]

    local result = math.random(1, 100)
    if result > 50 and result <= 75 then
      room:addPlayerMark(from, "@longchen_longnu", 1)
    elseif result > 75 then
      room:addPlayerMark(from, "@longchen_longnu", 2)
      return false
    end

    for _ = 1, result <= 50 and 2 or 1 do
      if not to:isAlive() then
        break
      end

      if choice == "lonchen_damage" then
        room:damage{
          from = effect.from,
          to = to,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = skillName,
        }
      else
        to:drawCards(1, skillName)

        if to:isAlive() and to:isWounded() then
          room:recover{
            who = to,
            num = 1,
            recoverBy = from,
            skillName = skillName,
          }
        end
      end
    end
  end,
})

return longchen
