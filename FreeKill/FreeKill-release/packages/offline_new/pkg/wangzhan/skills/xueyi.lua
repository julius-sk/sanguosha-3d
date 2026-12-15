
local xueyi = fk.CreateSkill {
  name = "wzzz__xueyi",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__xueyi"] = "血裔",
  [":wzzz__xueyi"] = "主公技，锁定技，你的手牌上限+2X（X为其他群势力角色数）。你杀死忠臣不执行奖惩。"..
  "每回合限一次，当你使用牌指定其他群势力角色为目标后，你摸一张牌。",

  ["$wzzz__xueyi1"] = "世受皇恩，威震海内！",
  ["$wzzz__xueyi2"] = "四世三公，名冠天下！",
}

xueyi:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(xueyi.name) then
      local n = 0
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p ~= player and p.kingdom == "qun" then
          n = n + 1
        end
      end
      return n * 2
    end
  end,
})

xueyi:addEffect(fk.BuryVictim, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xueyi.name) and
      target.role == "loyalist" and data.killer == player
  end,
  on_use = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.skip_reward_punish = true
  end,
})

xueyi:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xueyi.name) and
      data.to ~= player and data.to.kingdom == "qun" and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, xueyi.name)
  end,
})

return xueyi
