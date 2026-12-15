
local mengjing = fk.CreateSkill {
  name = "wzzz__mengjing",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["wzzz__mengjing"] = "盟旌",
  [":wzzz__mengjing"] = "主公技，其他群势力角色杀死一名角色后，其可以回复1点体力或摸Y张牌（Y为死亡角色所在阵营的存活角色数且至多为2）。",

  ["$wzzz__mengjing1"] = "董贼势大，非一家之力可敌。",
  ["$wzzz__mengjing2"] = "联关东雄兵，降西凉虎狼。",
}

mengjing:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mengjing.name) and
      data.killer and data.killer.kingdom == "qun" and data.killer ~= player and not data.killer.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = math.min(#target:getFriends(), 2)
    local choices = { "recover", "draw"..n, "Cancel" }
    if n == 0 then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(data.killer, {
      choices = choices,
      skill_name = mengjing.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "recover" then
      room:recover{
        who = data.killer,
        num = 1,
        recoverBy = data.killer,
        skillName = mengjing.name,
      }
    else
      local n = math.min(#target:getFriends(), 2)
      data.killer:drawCards(n, mengjing.name)
    end
  end,
})

return mengjing
