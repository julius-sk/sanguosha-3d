
local choujin = fk.CreateSkill {
  name = "wzzz__choujin",
}

Fk:loadTranslationTable{
  ["wzzz__choujin"] = "筹进",
  [":wzzz__choujin"] = "游戏开始时，你可以令一名其他角色获得“筹进”标记：每回合限一次，一名角色对有“筹进”标记的角色造成伤害后，伤害来源可以摸一张牌。",

  ["#wzzz__choujin-choose"] = "筹进：标记一名角色，对该角色造成伤害后可以摸一张牌",
  ["@@wzzz__choujin"] = "筹进",
  ["#wzzz__choujin-draw"] = "筹进：是否摸一张牌？",

  ["$wzzz__choujin1"] = "预则立，不预则废！",
  ["$wzzz__choujin2"] = "就用你，给我军祭旗！",
}

choujin:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(choujin.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__choujin-choose",
      skill_name = choujin.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@wzzz__choujin", 1)
  end
})

choujin:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(choujin.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      data.to:getMark("@@wzzz__choujin") > 0 and target and not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(target, {
      skill_name = choujin.name,
      prompt = "#wzzz__choujin-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, choujin.name)
  end
})

return choujin
