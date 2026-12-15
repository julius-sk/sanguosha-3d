-- General: 柏灵筠 (tj080__bailingyun)
-- Skill: 御心 (tj080__yuxin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuxin.lua

local tj080__yuxin = fk.CreateSkill {
  name = "tj080__yuxin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj080__yuxin"] = "御心",
  [":tj080__yuxin"] = "限定技，当一名角色进入濒死状态时，你可以令其回复体力至X点（X为你的体力值且至少为1）。",

  ["#tj080__yuxin-invoke"] = "御心：是否令 %dest 回复体力至%arg？",

}

tj080__yuxin:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj080__yuxin.name) and
      player:usedSkillTimes(tj080__yuxin.name, Player.HistoryGame) == 0 and
      target.dying
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj080__yuxin.name,
      prompt = "#tj080__yuxin-invoke::"..target.id..":"..math.max(1, player.hp),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover {
      who = target,
      num = math.max(1, player.hp) - target.hp,
      recoverBy = player,
      skillName = tj080__yuxin.name,
    }
  end,
})

tj080__yuxin:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    return ai:getBenefitOfEvents(function(logic)
      logic:recover{
        who = target,
        num = math.max(1, ai.player.hp) - target.hp,
        recoverBy = ai.player,
      }
    end) >= 0
  end,
})

return tj080__yuxin
