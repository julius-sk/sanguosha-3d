
local tangguo = fk.CreateSkill {
  name = "tangguo",
}

Fk:loadTranslationTable{
  ["tangguo"] = "糖果",
  [":tangguo"] = "你使用牌指定自己为目标后，获得一个“糖果”。你使用牌指定其他角色为目标后，若“糖果”数大于其手牌数，其不能响应此牌。"..
  "出牌阶段限一次，你可以移去任意个“糖果”并摸等量的牌。",

  ["@tangguo"] = "糖果",
  ["#tangguo"] = "糖果：移去任意个“糖果”，摸等量的牌",

  ["$tangguo1"] = "人生就像一盒糖果，每天都是好味道！",
  ["$tangguo2"] = "我有好多棒棒糖！",
}

tangguo:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tangguo",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = player:getMark("@tangguo"),
    }
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and player:getMark("@tangguo") > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = self.interaction.data
    room:removePlayerMark(player, "@tangguo", n)
    player:drawCards(n, tangguo.name)
  end,
})

tangguo:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(tangguo.name) then
      if data.to == player then
        return true
      else
        return player:getMark("@tangguo") > data.to:getHandcardNum()
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    if data.to == player then
      player.room:addPlayerMark(player, "@tangguo", 1)
    else
      data:setDisresponsive(data.to)
    end
  end,
})

tangguo:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tangguo", 0)
end)

return tangguo
