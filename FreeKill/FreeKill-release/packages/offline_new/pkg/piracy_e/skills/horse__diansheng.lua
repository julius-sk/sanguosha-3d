local diansheng = fk.CreateSkill {
  name = "horse__diansheng",
}

Fk:loadTranslationTable{
  ["horse__diansheng"] = "典胜",
  [":horse__diansheng"] = "每回合限一次，一名其他角色造成伤害后，你可以消耗1点速度，令其选择至多两项："..
  "1.摸两张牌；2.回复1点体力；3.使用一张牌；4.重铸两张牌。然后你执行剩余选项。",

  ["#horse__diansheng-invoke"] = "典胜：消耗1点速度，%dest 执行至多两项，你执行其余选项",
  ["#horse__diansheng-choice"] = "典胜：执行至多两项，%src 执行其余选项",
  ["horse__diansheng_use"] = "使用一张牌",
  ["#horse__diansheng-use"] = "典胜：请使用一张牌",
  ["horse__diansheng_recast"] = "重铸两张牌",
  ["#horse__diansheng-recast"] = "典胜：请重铸两张牌",
}

diansheng:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(diansheng.name) and target ~= player and target and
      not target.dead and player:getMark("@ofl_speed") > 0 and
      player:usedSkillTimes(diansheng.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = diansheng.name,
      prompt = "#horse__diansheng-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = { target }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl_speed", 1)
    local choices = { "draw2", "recover", "horse__diansheng_use", "horse__diansheng_recast" }
    local choice = room:askToChoices(target, {
      choices = choices,
      min_num = 1,
      max_num = 2,
      skill_name = diansheng.name,
      prompt = "#horse__diansheng-choice:"..player.id,
      cancelable = true,
    })
    if #choice > 0 then
      if table.contains(choice, "draw2") then
        table.remove(choices, 1)
        target:drawCards(2, diansheng.name)
      end
      if table.contains(choice, "recover") and not target.dead then
        table.removeOne(choices, "recover")
        room:recover{
          who = target,
          num = 1,
          recoverBy = target,
          skillName = diansheng.name,
        }
      end
      if table.contains(choice, "horse__diansheng_use") and not target.dead then
        if room:askToPlayCard(target, {
          skill_name = diansheng.name,
          prompt = "#horse__diansheng-use",
          cancelable = true,
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
        }) then
          table.removeOne(choices, "horse__diansheng_use")
        end
      end
      if table.contains(choice, "horse__diansheng_recast") and #target:getCardIds("he") > 1 then
        table.removeOne(choices, "horse__diansheng_recast")
        local cards = room:askToCards(target, {
          min_num = 2,
          max_num = 2,
          skill_name = diansheng.name,
          prompt = "#horse__diansheng-recast",
          cancelable = false,
        })
        room:recastCard(cards, target, diansheng.name)
      end
    end
    if player.dead then return end
      if table.contains(choices, "draw2") then
        player:drawCards(2, diansheng.name)
      end
      if table.contains(choices, "recover") and not player.dead then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = diansheng.name,
        }
      end
      if table.contains(choices, "horse__diansheng_use") and not player.dead then
        room:askToPlayCard(player, {
          skill_name = diansheng.name,
          prompt = "#horse__diansheng-use",
          cancelable = true,
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
        })
      end
      if table.contains(choices, "horse__diansheng_recast") and #player:getCardIds("he") > 1 then
        local cards = room:askToCards(player, {
          min_num = 2,
          max_num = 2,
          skill_name = diansheng.name,
          prompt = "#horse__diansheng-recast",
          cancelable = false,
        })
        room:recastCard(cards, player, diansheng.name)
      end
  end,
})

return diansheng
