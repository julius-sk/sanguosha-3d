
local zhiti = fk.CreateSkill{
  name = "ofl2__zhiti",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl2__zhiti"] = "止啼",
  [":ofl2__zhiti"] = "锁定技，若已受伤的角色数大于等于：1，你的手牌上限+1；2，你的摸牌阶段摸牌数+2；"..
  "3，结束阶段，你废除一名角色一个装备栏。",

  ["#ofl2__zhiti-choose"] = "止啼：废除一名角色的一个装备栏",

  ["$ofl2__zhiti1"] = "敌无心恋战，亦无力嚎哭乎？",
  ["$ofl2__zhiti2"] = "定教吴儿，闻名止啼！",
}

zhiti:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhiti.name) and player.phase == Player.Finish and
      #table.filter(player.room:getAlivePlayers(false), function (p)
        return p:isWounded()
      end) >= 3 and
      table.find(player.room:getAlivePlayers(false), function (p)
        return #p:getAvailableEquipSlots() > 0
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return #p:getAvailableEquipSlots() > 0
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = zhiti.name,
      prompt = "#ofl2__zhiti-choose",
      cancelable = false,
    })[1]
    local slot = room:askToChoice(player, {
      choices = to:getAvailableEquipSlots(),
      skill_name = zhiti.name,
    })
    room:abortPlayerArea(to, slot)
  end,
})

zhiti:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhiti.name) and
      #table.filter(player.room:getAlivePlayers(false), function(p)
        return p:isWounded()
      end) >= 2
  end,
  on_use = function (self, event, target, player, data)
    data.n = data.n + 2
  end,
})

zhiti:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(zhiti.name) and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:isWounded()
      end) then
      return 1
    end
  end,
})

return zhiti
