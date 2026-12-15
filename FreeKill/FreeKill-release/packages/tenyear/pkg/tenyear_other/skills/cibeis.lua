
local cibeis = fk.CreateSkill {
  name = "cibeis",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryTurn] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["cibeis"] = "慈悲",
  [":cibeis"] = "每回合每名角色限一次，当你对其他角色造成伤害时，你可以防止此伤害，摸五张牌。",

  ["#cibeis-invoke"] = "慈悲：你可以防止对 %dest 造成的伤害，摸五张牌",

  ["$cibeis1"] = "生亦何欢，死亦何苦。",
  ["$cibeis2"] = "我欲成佛，天下无魔；我欲成魔，佛奈我何？",
}

cibeis:addEffect(fk.DetermineDamageCaused, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cibeis.name) and
      player ~= data.to and not data.prevented and
      cibeis:withinBranchTimesLimit(player, tostring(data.to.id), Player.HistoryTurn)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = cibeis.name,
      prompt = "#cibeis-invoke::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to }, history_branch = tostring(data.to.id) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player:drawCards(5, cibeis.name)
  end,
})

return cibeis
