
local yicheng = fk.CreateSkill {
  name = "wzzz__yicheng",
}

Fk:loadTranslationTable{
  ["wzzz__yicheng"] = "疑城",
  [":wzzz__yicheng"] = "与你相邻的角色成为【杀】的目标后，你可以令其摸一张牌，然后弃置一张牌。",

  ["#wzzz__yicheng-invoke"] = "疑城：是否令 %dest 摸一张牌并弃置一张牌？",

  ["$wzzz__yicheng1"] = "不怕死，就尽管放马过来！",
  ["$wzzz__yicheng2"] = "待末将布下疑城，以退曹贼。",
}

yicheng:addEffect(fk.TargetConfirmed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yicheng.name) and data.card.trueName == "slash" and
      (player:getNextAlive() == target or target:getNextAlive() == player)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = yicheng.name,
      prompt = "#wzzz__yicheng-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, yicheng.name)
    if not target.dead then
      room:askToDiscard(target, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = yicheng.name,
        cancelable = false,
      })
    end
  end,
})

return yicheng
