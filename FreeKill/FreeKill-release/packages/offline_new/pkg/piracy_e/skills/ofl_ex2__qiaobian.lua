local qiaobian = fk.CreateSkill {
  name = "ofl_ex2__qiaobian",
}

Fk:loadTranslationTable{
  ["ofl_ex2__qiaobian"] = "巧变",
  [":ofl_ex2__qiaobian"] = "你的阶段开始前（准备阶段和结束阶段除外），你可以跳过之，若以此法跳过："..
  "摸牌阶段，你可以获得至多三名角色各一张牌；出牌阶段，你可以令一名其他角色于本回合结束时执行一个额外的出牌阶段。",

  ["#ofl_ex2__qiaobian-invoke"] = "巧变：你可以跳过 %arg",
  ["#ofl_ex2__qiaobian-prey"] = "巧变：你可以获得至多三名角色各一张牌",
  ["#ofl_ex2__qiaobian-choose"] = "巧变：你可以令一名角色于本回合结束时执行一个额外的出牌阶段",

  ["$ofl_ex2__qiaobian1"] = "军势无常，策岂可有常？",
  ["$ofl_ex2__qiaobian2"] = "用兵之法，在于度势定策而巧为之。",
}

qiaobian:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaobian.name) and not data.skipped and
      data.phase > Player.Start and data.phase < Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qiaobian.name,
      prompt = "#ofl_ex2__qiaobian-invoke:::"..Util.PhaseStrMapper(data.phase),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    if data.phase == Player.Draw then
      local targets = table.filter(room.alive_players, function(p)
        return not p:isNude()
      end)
      if #targets > 0 then
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 3,
          targets = targets,
          skill_name = qiaobian.name,
          prompt = "#ofl_ex2__qiaobian-prey",
          cancelable = true,
        })
        if #tos > 0 then
          room:sortByAction(tos)
          for _, p in ipairs(tos) do
            if player.dead then return end
            if not p:isNude() then
              local id = room:askToChooseCard(player, {
                target = p,
                flag = "he",
                skill_name = qiaobian.name,
              })
              room:obtainCard(player, id, false, fk.ReasonPrey, player, qiaobian.name)
            end
          end
        end
      end
    elseif data.phase == Player.Play and #room:getOtherPlayers(player, false) > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = qiaobian.name,
        prompt = "#ofl_ex2__qiaobian-choose",
        cancelable = true,
      })
      if #to > 0 then
        local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
        if turn_event ~= nil then
          turn_event:addCleaner(function()
            to[1]:gainAnExtraPhase(Player.Play, qiaobian.name, false)
          end)
        end
      end
    end
  end,
})

return qiaobian
