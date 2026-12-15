
local jiuzhu = fk.CreateSkill {
  name = "wzzz__jiuzhu",
  tags = { Skill.Limited },
  related_skills = { "yajiao" },
}

Fk:loadTranslationTable{
  ["wzzz__jiuzhu"] = "救主",
  [":wzzz__jiuzhu"] = "限定技，当一名其他角色进入濒死状态时，你可以失去〖冲阵〗并选择一项：1.令其回复1点体力，你获得〖涯角〗；2.令一名角色摸三张牌。",

  ["#wzzz__jiuzhu-invoke"] = "救主：你可以失去“冲阵”并选择一项",
  ["wzzz__jiuzhu_recover"] = "%dest回复1点体力，你获得“涯角”",
  ["wzzz__jiuzhu_draw"] = "令一名角色摸三张牌",
  ["#wzzz__jiuzhu-choose"] = "救主：令一名角色摸三张牌",

  ["$wzzz__jiuzhu1"] = "",
  ["$wzzz__jiuzhu2"] = "",
}

jiuzhu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiuzhu.name) and
      target ~= player and player:hasSkill("chongzhen", true) and player:usedSkillTimes(jiuzhu.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "wzzz__jiuzhu_recover::"..target.id, "wzzz__jiuzhu_draw", "Cancel" },
      skill_name = jiuzhu.name,
      prompt = "#wzzz__jiuzhu-invoke",
    })
    if choice ~= "Cancel" then
      if choice == "wzzz__jiuzhu_draw" then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room.alive_players,
          skill_name = jiuzhu.name,
          prompt = "#wzzz__jiuzhu-choose",
          cancelable = true,
        })
        if #to > 0 then
          event:setCostData(self, { tos = to, choice = choice })
          return true
        end
      else
        event:setCostData(self, { choice = choice })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-chongzhen")
    local choice = event:getCostData(self).choice
    if choice ~= "wzzz__jiuzhu_draw" then
      if not target.dead then
        room:recover{
          who = target,
          num = 1,
          recoverBy = player,
          skillName = jiuzhu.name,
        }
      end
      if not player.dead then
        room:handleAddLoseSkills(player, "yajiao")
      end
    else
      local to = event:getCostData(self).tos[1]
      if not to.dead then
        to:drawCards(3, jiuzhu.name)
      end
    end
  end,
})

return jiuzhu
