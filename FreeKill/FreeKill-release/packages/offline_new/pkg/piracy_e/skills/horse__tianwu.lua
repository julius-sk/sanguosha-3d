local tianwu = fk.CreateSkill {
  name = "horse__tianwu",
}

Fk:loadTranslationTable{
  ["horse__tianwu"] = "天舞",
  [":horse__tianwu"] = "出牌阶段，你可以消耗1点速度，令你本阶段使用的下一张牌额外指定所有与目标角色相邻的角色为目标。",

  ["#horse__tianwu"] = "天舞：消耗1点速度，本阶段下一张牌额外指定目标相邻角色为目标",
  ["@@horse__tianwu-phase"] = "天舞",
}

tianwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#horse__tianwu",
  can_use = function (self, player)
    return player:getMark("@ofl_speed") > 0
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@ofl_speed", 1)
    room:setPlayerMark(player, "@@horse__tianwu-phase", 1)
  end
})

tianwu:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@horse__tianwu-phase") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@horse__tianwu-phase", 0)
    local targets = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      if table.contains(data:getExtraTargets({ bypass_distances = true, bypass_times = true }), p) and
        table.find(data.tos, function (q)
          return p:getNextAlive() == q or q:getNextAlive() == p
        end) then
        room:doIndicate(player, {p})
        table.insert(targets, p)
      end
    end
    for _, p in ipairs(targets) do
      data:addTarget(p)
    end
  end,
})

return tianwu
