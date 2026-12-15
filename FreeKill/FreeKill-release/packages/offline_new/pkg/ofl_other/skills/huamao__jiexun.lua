local jiexun = fk.CreateSkill {
  name = "huamao__jiexun",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__jiexun"] = "诫训",
  [":huamao__jiexun"] = "结束阶段，你可以令一名其他角色摸等同于场上<font color='red'>♦</font>牌数的牌，然后弃置X张牌（X为本技能发动过的次数）。",

  [":huamao__jiexun_inner"] = "结束阶段，你可以令一名其他角色摸等同于场上{1}牌数的牌，然后弃置X张牌（X为本技能发动过的次数）。",

  ["@huamao__jiexun"] = "诫训",
}

jiexun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiexun.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, p in ipairs(room.alive_players) do
      n = n + #table.filter(p:getCardIds("ej"), function(id)
        return Fk:getCardById(id):getSuitString(true) == (player:getTableMark("huamao_suit")[jiexun.name] or "log_diamond")
      end)
    end
    local m = player:getMark("@huamao__jiexun") + 1
    local to = room:askToChoosePlayers(player, {
      skill_name = jiexun.name,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#jiexun-choose:::"..n..":"..m,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to, choices = { n, m } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@huamao__jiexun")
    local to = event:getCostData(self).tos[1]
    local n = event:getCostData(self).choices[1]
    local m = event:getCostData(self).choices[2]
    if n > 0 then
      to:drawCards(n, jiexun.name)
    end
    if to:isNude() or to.dead then return end
    local throw = room:askToDiscard(to, {
      min_num = m,
      max_num = m,
      include_equip = true,
      skill_name = jiexun.name,
      cancelable = false,
      skip = true,
    })
    room:throwCard(throw, jiexun.name, to, to)
  end,
})

jiexun:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@huamao__jiexun", 0)
end)

return jiexun
