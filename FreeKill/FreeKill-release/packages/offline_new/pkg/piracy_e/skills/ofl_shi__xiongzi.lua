
local xiongzi = fk.CreateSkill {
  name = "ofl_shi__xiongzi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl_shi__xiongzi"] = "雄姿",
  [":ofl_shi__xiongzi"] = "限定技，准备阶段，你可以令你的〖炽沄〗〖焰洄〗和〖焚涛〗改为执行所有选项，然后你摸两张牌并横置所有其他角色。",

  ["#ofl_shi__xiongzi-invoke"] = "雄姿：你的技能改为执行所有选项，摸两张牌并横置所有其他角色",
  ["@@ofl_shi__xiongzi"] = "雄姿",

  ["$ofl_shi__xiongzi1"] = "纵有波汹浪涌，岂阻江海奔流？",
  ["$ofl_shi__xiongzi2"] = "雄图尽展，坐待天下归吴。",
  ["$ofl_shi__xiongzi3"] = "以吾一人薪火，焚没百万庸贼。",
  ["$ofl_shi__xiongzi4"] = "九州犹在，试问谁主沉浮？",
}

xiongzi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiongzi.name) and player.phase == Player.Start and
      player:usedSkillTimes(xiongzi.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiongzi.name,
      prompt = "#ofl_shi__xiongzi-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@ofl_shi__xiongzi", 1)
    player:drawCards(2, xiongzi.name)
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        p:setChainState(true)
      end
    end
  end,
})

return xiongzi
