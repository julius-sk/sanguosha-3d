-- General: 戏志才 (tj042__xizhicai) / Skill: 先辅 (tj042__xianfu)
-- adapted from ol/pkg/xinghe/skills/xianfu.lua (FreeKill community package, GPL-3.0)
local tj042__xianfu = fk.CreateSkill{
  name = "tj042__xianfu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj042__xianfu"] = "先辅",
  [":tj042__xianfu"] = "锁定技，游戏开始时，你选择一名其他角色，当其受到伤害后，你受到等量的无来源普通伤害，当其回复体力后，你回复等量的体力。",

  ["@[chara]tj042__xianfu"] = "先辅",
  ["#tj042__xianfu-choose"] = "先辅：请选择要先辅的角色",

}

tj042__xianfu:addEffect(fk.GameStart, {
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj042__xianfu.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj042__xianfu.name,
      prompt = "#tj042__xianfu-choose",
      cancelable = false,
      no_indicate = true,
    })[1]
    room:setPlayerMark(player, tj042__xianfu.name, to)
  end,
})

tj042__xianfu:addEffect(fk.Damaged, {
  anim_type = "negative",
  audio_index = { 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj042__xianfu.name) and
      player:getMark(tj042__xianfu.name) == target
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@[chara]tj042__xianfu", target.id)
    room:damage{
      to = player,
      damage = data.damage,
      skillName = tj042__xianfu.name,
    }
  end,
})

tj042__xianfu:addEffect(fk.HpRecover, {
  anim_type = "support",
  audio_index = { 5, 6 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj042__xianfu.name) and
      player:getMark(tj042__xianfu.name) == target and player:isWounded()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@[chara]tj042__xianfu", target.id)
    room:recover{
      who = player,
      num = data.num,
      recoverBy = player,
      skillName = tj042__xianfu.name,
    }
  end,
})

tj042__xianfu:addEffect(fk.Death, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark(tj042__xianfu.name) == target
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@[chara]tj042__xianfu", 0)
    room:setPlayerMark(player, tj042__xianfu.name, 0)
  end,
})

tj042__xianfu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    local ret = ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic.benefit = ai:needHelp(p)
      end,
    })
    return ret
  end,
})

return tj042__xianfu
