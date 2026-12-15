
local xuming = fk.CreateSkill {
  name = "xuming",
}

Fk:loadTranslationTable {
  ["xuming"] = "虚名",
  [":xuming"] = "当你成为牌的唯一目标时，你可以摸X张牌，若X大于2，你须将手牌数调整至此回合开始时的数量（X为此技能本回合发动次数且最多为5）。",

  ["#xuming1-invoke"] = "虚名：你可以摸%arg张牌，然后将手牌数调整至%arg2张",

  ["$xuming1"] = "",
  ["$xuming2"] = "",
}

xuming:addEffect(fk.TargetConfirming, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuming.name) and
      data:isOnlyTarget(player)
  end,
  on_cost = function(self, event, target, player, data)
    local n = math.min(player:usedSkillTimes(xuming.name, Player.HistoryTurn) + 1, 5)
    return player.room:askToSkillInvoke(player, {
      skill_name = xuming.name,
      prompt = "#xuming-invoke:::" .. n .. ":" .. player:getMark("xuming-turn"),
    })
  end,
  on_use = function(self, event, target, player, data)
    local n = math.min(player:usedSkillTimes(xuming.name, Player.HistoryTurn), 5)
    player:drawCards(n, xuming.name)
    if player.dead or n <= 2 then return end
    n = player:getHandcardNum() - player:getMark("xuming-turn")
    if n > 0 then
      player.room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = xuming.name,
        cancelable = false,
      })
    elseif n < 0 then
      player:drawCards(-n, xuming.name)
    end
  end,
})

xuming:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(xuming.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "xuming-turn", player:getHandcardNum())
  end,
})

xuming:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "xuming-turn", 0)
end)

xuming:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return xuming
