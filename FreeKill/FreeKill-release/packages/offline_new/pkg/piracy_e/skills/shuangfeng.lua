
local shuangfeng = fk.CreateSkill {
  name = "shuangfeng",
  related_skills = { "guiren", "yichix" }
}

Fk:loadTranslationTable{
  ["shuangfeng"] = "双锋",
  [":shuangfeng"] = "回合开始时，你可以令本回合所有阶段改为出牌/摸牌阶段并获得〖归刃〗/〖义驰〗直到回合结束。",

  ["#shuangfeng-invoke"] = "双锋：你可以令本回合所有阶段改为出牌/摸牌阶段并获得对应技能",
  ["shuangfeng_play"] = "所有阶段改为出牌阶段，本回合获得“归刃”",
  ["shuangfeng_draw"] = "所有阶段改为摸牌阶段，本回合获得“义驰”",
}

shuangfeng:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shuangfeng.name)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = shuangfeng.name,
      prompt = "#shuangfeng-invoke",
      choices = { "shuangfeng_play", "shuangfeng_draw" },
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(player, "shuangfeng-turn", choice)
    local skill = choice == "shuangfeng_play" and "guiren" or "yichix"
    if not player:hasSkill(skill, true) then
      room:handleAddLoseSkills(player, skill)
      room.logic:getCurrentEvent():findParent(GameEvent.Turn, true):addCleaner(function()
        room:handleAddLoseSkills(player, "-"..skill)
      end)
    end
  end,
})

shuangfeng:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.phase >= Player.Start and data.phase <= Player.Finish and
      not data.skipped and player:getMark("shuangfeng-turn") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.phase = player:getMark("shuangfeng-turn") == "shuangfeng_play" and Player.Play or Player.Draw
  end,
})

return shuangfeng