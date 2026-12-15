-- General: 神姜维 (tj370__shenjiangwei) / Skill: 神霈 (tj370__shenpei)
-- adapted from mobile/pkg/mobile_shiji/skills/shenpei.lua (FreeKill community package, GPL-3.0)
local shenpei = fk.CreateSkill{
  name = "tj370__shenpei",
  tags = { Skill.Limited },
  related_skills = { "tj370__huitian" },
}

Fk:loadTranslationTable{
  ["tj370__shenpei"] = "神霈",
  [":tj370__shenpei"] = "限定技，当你进入濒死时，你可以回复X点体力（X为你本局游戏进入过濒死的次数），对一名角色造成等量雷电伤害并获得“回天”。",

  ["#tj370__shenpei-invoke"] = "神霈：你可以回复%arg点体力并获得“回天”",
  ["#tj370__shenpei-choose"] = "神霈：对一名其他角色造成%arg点雷电伤害",

}

shenpei:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.hp < 1 and player:hasSkill(shenpei.name) and
      player:usedSkillTimes(shenpei.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = 0
    room.logic:getEventsOfScope(GameEvent.Dying, 1, function(e)
      if e.data.who == player then
        x = x + 1
      end
    end, Player.HistoryGame)
    return room:askToSkillInvoke(player, {skill_name = shenpei.name, prompt = "#tj370__shenpei-invoke:::" .. x,})
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = 0
    room.logic:getEventsOfScope(GameEvent.Dying, 1, function(e)
      if e.data.who == player then
        x = x + 1
      end
    end, Player.HistoryGame)
    room:recover {
      who = player,
      num = x,
      recoverBy = player,
      skillName = shenpei.name
    }
    if player.dead then return end
    room:handleAddLoseSkills(player, "tj370__huitian")
    if player.dead then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    room:damage {
      from = player,
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = others,
        skill_name = shenpei.name,
        prompt = "#tj370__shenpei-choose:::" .. x,
        cancelable = false,
      })[1],
      damage = x,
      damageType = fk.ThunderDamage,
      skillName = shenpei.name
    }
  end,
})

-- AI (batch3): always save ourselves; thunder damage to the lowest-hp enemy.
shenpei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
shenpei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local res = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    table.sort(res, function(a, b) return a.hp < b.hp end)
    return { res[1] or ai:getEnabledTargets()[1] }, 1
  end,
})

return shenpei
