
local zhenrui = fk.CreateSkill {
  name = "ofl__zhenrui",
}

Fk:loadTranslationTable{
  ["ofl__zhenrui"] = "振锐",
  [":ofl__zhenrui"] = "每名角色的结束阶段，你可以摸至多五张牌，然后对其使用等量张牌（有距离限制），你每少使用一张则失去1点体力，此技能本轮失效。",

  ["#ofl__zhenrui-choice"] = "振锐：你可以摸至多五张牌，然后对 %dest 使用等量张牌，每少使用一张则失去1点体力",
  ["#ofl__zhenrui-use"] = "振锐：对 %dest 使用一张牌（还剩%arg张），每少使用一张则失去1点体力",
}

zhenrui:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenrui.name) and target.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = room:askToNumber(player, {
      skill_name = zhenrui.name,
      prompt = "#ofl__zhenrui-choice::"..target.id,
      min = 1,
      max = 5,
      cancelable = true,
    })
    if n then
      event:setCostData(self, { num = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).num
    player:drawCards(n, zhenrui.name)
    while not player.dead and not target.dead and n > 0 do
      if room:askToPlayCard(player, {
        skill_name = zhenrui.name,
        pattern = ".",
        prompt = "#ofl__zhenrui-use::"..target.id..":"..n,
        cancelable = true,
        extra_data = {
          bypass_distances = false,
          bypass_times = true,
          exclusive_targets = { target.id },
        }
      }) then
        n = n - 1
      else
        break
      end
    end
    if n > 0 and not player.dead then
      room:loseHp(player, n, zhenrui.name)
      room:invalidateSkill(player, zhenrui.name, "-round")
    end
  end,
})

return zhenrui
