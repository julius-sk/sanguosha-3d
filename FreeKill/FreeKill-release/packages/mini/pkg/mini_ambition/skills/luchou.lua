local luchou = fk.CreateSkill {
  name = "luchou",
  max_branches_use_time = {
    ["luchou_chain"] = {
      [Player.HistoryRound] = 1,
    },
    ["luchou_draw"] = {
      [Player.HistoryRound] = 1,
    },
    ["luchou_slash"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["luchou"] = "勠仇",
  [":luchou"] = "每轮每项限一次，当你受到伤害后，你可以选择一项：1.你与至多X名其他角色进入“连环状态”；"..
  "2.你与处于“连环状态”的其他角色各摸X+1张牌；3.你使用的下一张【杀】额外结算X次（不可叠加）（为你本轮发动此技能的次数且包含本次）。",

  ["#luchou"] = "勠仇：你可以选择一项执行",
  ["luchou_chain"] = "你与至多%arg名其他角色进入“连环状态”",
  ["luchou_draw"] = "你与处于连环状态的其他角色各摸%arg张牌",
  ["luchou_slash"] = "你使用的下一张【杀】额外结算%arg次",
  ["#luchou-choose"] = "勠仇：选择至多%arg名其他角色，你与这些角色进入“连环状态”",
  ["@luchou"] = "勠仇",

  ["$luchou1"] = "今有二君相助，可共图大事矣。",
  ["$luchou2"] = "妾本弱质，力不能敌，还需将军一助。",
}

luchou:addEffect("active", {
  anim_type = "control",
  prompt = "#luchou",
  card_num = 0,
  target_num = 0,
  interaction = function (self, player)
    local n = player:usedSkillTimes(luchou.name, Player.HistoryRound) + 1
    local choices, all_choices = {}, {}
    table.insert(all_choices, "luchou_chain:::"..n)
    if luchou:withinBranchTimesLimit(player, "luchou_chain", Player.HistoryRound) then
      table.insert(choices, "luchou_chain:::"..n)
    end
    table.insert(all_choices, "luchou_draw:::"..(n + 1))
    if luchou:withinBranchTimesLimit(player, "luchou_draw", Player.HistoryRound) then
      table.insert(choices, "luchou_draw:::"..(n + 1))
    end
    table.insert(all_choices, "luchou_slash:::"..n)
    if luchou:withinBranchTimesLimit(player, "luchou_slash", Player.HistoryRound) then
      table.insert(choices, "luchou_slash:::"..n)
    end
    return UI.ComboBox { choices = choices , all_choices = all_choices }
  end,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
      table.contains(player:getTableMark("shizhu_choices"), 1) and
      player:usedSkillTimes(luchou.name, Player.HistoryRound) < 3
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = string.split(self.interaction.data, ":")[1]
    player:addSkillBranchUseHistory(luchou.name, choice, 1)
    local n = player:usedSkillTimes(luchou.name, Player.HistoryRound)
    if choice == "luchou_chain" then
      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return not p.chained
      end)
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = n,
        targets = targets,
        skill_name = luchou.name,
        prompt = "#luchou-choose:::"..n,
        cancelable = true,
      })
      table.insert(tos, player)
      room:sortByAction(tos)
      for _, p in ipairs(tos) do
        if not p.dead and not p.chained then
          p:setChainState(true)
        end
      end
    elseif choice == "luchou_draw" then
      n = n + 1
      player:drawCards(n, luchou.name)
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if p.chained and not p.dead then
          p:drawCards(n, luchou.name)
        end
      end
    elseif choice == "luchou_slash" then
      room:setPlayerMark(player, "@luchou", n)
    end
  end,
})

luchou:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(luchou.name) and
      player:usedSkillTimes(luchou.name, Player.HistoryRound) < 3
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = luchou.name,
      prompt = "#luchou",
      cancelable = true,
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { choice = dat.interaction })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local skill = Fk.skills[luchou.name]
    skill.interaction = skill.interaction or {}
    skill.interaction.data = event:getCostData(self).choice
    skill:onUse(player.room, {
      from = player,
      tos = {},
    })
  end,
})

luchou:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player:getMark("@luchou") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalEffect = (data.additionalEffect or 0) + player:getMark("@luchou")
    player.room:setPlayerMark(player, "@luchou", 0)
  end,
})

return luchou
