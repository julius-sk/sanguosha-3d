
local tuzhi = fk.CreateSkill {
  name = "tuzhi",
  tags = { Skill.Ambition, Skill.Compulsory },
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

Fk:loadTranslationTable{
  ["tuzhi"] = "图治",
  [":tuzhi"] = "<a href='AmbitionSkill'>移志技</a>，锁定技，每轮限一次，回合结束后，你令一名其他角色执行一个："..
  "昔：只有出牌阶段的额外回合；今：没有出牌阶段的额外回合。若其未于此额外回合对另一名其他角色造成过伤害，你将此技能目标修改为自己，然后移志。",

  [miniUtil.getAmbitionMarkFullName(tuzhi.name)] = "图治",
  ["#tuzhi-choose"] = "图治：令一名其他角色执行一个只有出牌阶段的额外回合",

  ["$tuzhi1"] = "",
  ["$tuzhi2"] = "",
}

tuzhi:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tuzhi.name) and player.phase == Player.Finish and
      player:usedSkillTimes(tuzhi.name, Player.HistoryRound) == 0 and
      (#player.room:getOtherPlayers(player, false) > 0 or miniUtil.getAmbitionSkillState(player, tuzhi.name) == miniUtil.AmbitionNow)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if miniUtil.getAmbitionSkillState(player, tuzhi.name) == miniUtil.AmbitionPast then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = tuzhi.name,
        prompt = "#tuzhi-choose",
        cancelable = false,
      })[1]
      to:gainAnExtraTurn(true, tuzhi.name, { Player.Play }, { from = player })
    else
      player:gainAnExtraTurn(true, tuzhi.name, { Player.Start, Player.Judge, Player.Draw, Player.Discard, Player.Finish })
    end
  end,
})

tuzhi:addEffect(fk.TurnEnd, {
  anim_type = "switch",
  can_trigger = function (self, event, target, player, data)
    return data.reason == tuzhi.name and (data.extra_data or {}).from == player and
      miniUtil.canChangeAmbition(player, tuzhi.name) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == target and e.data.to ~= target and e.data.to ~= player
      end, Player.HistoryTurn) == 0
  end,
  on_use = function (self, event, target, player, data)
    miniUtil.changeAmbition(player, tuzhi.name)
  end,
})

tuzhi:addAcquireEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, tuzhi.name)
end)

tuzhi:addLoseEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, tuzhi.name, true)
end)

return tuzhi
