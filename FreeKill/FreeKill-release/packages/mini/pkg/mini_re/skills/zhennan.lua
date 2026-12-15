
local zhennan = fk.CreateSkill {
  name = "mini__zhennan",
}

Fk:loadTranslationTable{
  ["mini__zhennan"] = "镇南",
  [":mini__zhennan"] = "当你成为锦囊牌的目标后，若此牌的目标数大于1，你可以对一名其他角色造成1点伤害。",

  ["#mini__zhennan-choose"] = "镇南：你可以对一名其他角色造成1点伤害",

  ["$mini__zhennan1"] = "并骑雪花驹，随君定蛮夷。",
  ["$mini__zhennan2"] = "将军征蛮境，妾身守南中。",
}

zhennan:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhennan.name) and
      data.card:isCommonTrick() and #data.use.tos > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = player.room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mini__zhennan-choose",
      skill_name = zhennan.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      skillName = zhennan.name,
    }
  end,
})

return zhennan
