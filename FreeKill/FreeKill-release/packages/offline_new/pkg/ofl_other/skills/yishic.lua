
local yishic = fk.CreateSkill {
  name = "yishic",
  tags = { Skill.Limited },
  related_skills = { "fangzhu" },
}

Fk:loadTranslationTable {
  ["yishic"] = "遗世",
  [":yishic"] = "限定技，出牌阶段，你可以对所有其他角色发动〖放逐〗，然后所有其他角色本局游戏获得仅能对你发动的〖放逐〗。",

  ["#yishic"] = "遗世：对所有其他角色发动“放逐”，其获得仅能对你发动的“放逐”",
}

yishic:addEffect("active", {
  anim_type = "control",
  prompt = "#yishic",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(yishic.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    for _, to in ipairs(room:getOtherPlayers(player)) do
      if not to.dead then
        to:turnOver()
        if not to.dead and player:getLostHp() > 0 then
          to:drawCards(player:getLostHp(), "fangzhu")
        end
      end
    end
    if player.dead then return end
    for _, to in ipairs(room:getOtherPlayers(player)) do
      if not to.dead then
        room:addTableMarkIfNeed(to, yishic.name, player)
        room:handleAddLoseSkills(to, "yishic__fangzhu")
      end
    end
  end,
})

return yishic