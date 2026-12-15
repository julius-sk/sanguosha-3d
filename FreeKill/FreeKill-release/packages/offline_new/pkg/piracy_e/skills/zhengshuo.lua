
local zhengshuo = fk.CreateSkill {
  name = "ofl_shi__zhengshuo",
}

Fk:loadTranslationTable{
  ["ofl_shi__zhengshuo"] = "正朔",
  [":ofl_shi__zhengshuo"] = "出牌阶段限一次，你可以令所有角色弃置所有手牌，然后依次摸四张牌。牌堆洗牌后，此技能失效。",

  ["#ofl_shi__zhengshuo"] = "正朔：令所有角色弃置所有手牌，然后各摸四张牌",

  ["$ofl_shi__zhengshuo1"] = "安帝以来，唯有名号，尺土一民，皆非汉有。",
  ["$ofl_shi__zhengshuo2"] = "孙权在远称臣，此即天人之应也。",
}

zhengshuo:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_shi__zhengshuo",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getAlivePlayers() }
  end,
  on_use = function(self, room, effect)
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead then
        p:throwAllCards("h", zhengshuo.name)
      end
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead then
        p:drawCards(4, zhengshuo.name)
      end
    end
  end,
})

zhengshuo:addEffect(fk.AfterDrawPileShuffle, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(zhengshuo.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:invalidateSkill(player, zhengshuo.name)
  end,
})

return zhengshuo
