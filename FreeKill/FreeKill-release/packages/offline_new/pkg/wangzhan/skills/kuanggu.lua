
local kuanggu = fk.CreateSkill{
  name = "wzzz__kuanggu",
  max_branches_use_time = {
    ["beishui"] = {
      [Player.HistoryTurn] = 1
    },
  },
}

Fk:loadTranslationTable {
  ["wzzz__kuanggu"] = "狂骨",
  [":wzzz__kuanggu"] = "当你对距离1以内的一名角色造成伤害后，你可以选择一项：1.回复1点体力；2.摸一张牌；"..
  "3.回复1点体力并摸一张牌，然后弃置一张牌，令你此阶段内使用【杀】的次数+1（每回合限一次）。",

  ["wzzz__kuanggu_beishui"] = "背水：弃一张牌，此阶段使用【杀】次数+1",

  ["$wzzz__kuanggu1"] = "狂傲在骨不可去，杀尽侵我汉境兵！",
  ["$wzzz__kuanggu2"] = "莫言曹魏骁勇将，敢教此刀斩阎罗！",
}

kuanggu:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuanggu.name) and (data.extra_data or {}).wzzz__kuanggu_check
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1", "Cancel" }
    if kuanggu:withinBranchTimesLimit(player, "beishui", Player.HistoryTurn) then
      table.insert(choices, 2, "wzzz__kuanggu_beishui")
    end
    if player:isWounded() then
      table.insert(choices, 1, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = kuanggu.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice ~= "draw1" then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = kuanggu.name
      }
      if player.dead then return end
    end
    if choice ~= "recover" then
      player:drawCards(1, kuanggu.name)
      if player.dead then return end
    end
    if choice == "wzzz__kuanggu_beishui" then
      player:addSkillBranchUseHistory(kuanggu.name, "beishui", 1)
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", 1)
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = kuanggu.name,
        cancelable = false,
      })
    end
  end,
})

kuanggu:addEffect(fk.BeforeHpChanged, {
  can_refresh = function(self, event, target, player, data)
    return data.damageEvent and player == data.damageEvent.from and player:compareDistance(target, 2, "<")
  end,
  on_refresh = function(self, event, target, player, data)
    data.damageEvent.extra_data = data.damageEvent.extra_data or {}
    data.damageEvent.extra_data.wzzz__kuanggu_check = true
  end,
})

return kuanggu