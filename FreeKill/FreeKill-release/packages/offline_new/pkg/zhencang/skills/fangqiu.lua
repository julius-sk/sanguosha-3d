
local fangqiu = fk.CreateSkill {
  name = "cqym__fangqiu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["cqym__fangqiu"] = "方遒",
  [":cqym__fangqiu"] = "限定技，当你因〖演策〗放置牌后，你可以展示武将牌上的所有牌，直到本轮结束你因〖演策〗获得的牌数翻倍。",

  ["#cqym__fangqiu-invoke"] = "方遒：是否令本次“演策”预测公开，本轮摸牌数翻倍？",

  ["$cqym__fangqiu1"] = "胜战在即，行此大势可定。",
  ["$cqym__fangqiu2"] = "亮有一策，可助完全。",
  ["$cqym__fangqiu3"] = "已有胜算七成，此策当再添三分。",
}

fangqiu:addEffect(fk.AfterSkillEffect, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fangqiu.name) and
      player:usedSkillTimes(fangqiu.name, Player.HistoryGame) == 0 and
      data.skill.name == "cqym__yance" and
      #player:getPile("@[cqym__yance]") > 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fangqiu.name,
      prompt = "#cqym__fangqiu-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "cqym__fangqiu-round", 1)
  end,
})

return fangqiu
