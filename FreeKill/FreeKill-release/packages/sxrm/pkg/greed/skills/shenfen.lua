
local shenfen = fk.CreateSkill {
  name = "sx__shenfen",
}

Fk:loadTranslationTable{
  ["sx__shenfen"] = "神愤",
  [":sx__shenfen"] = "出牌阶段限一次，你可以弃6枚“暴怒”，对所有其他角色各造成1点伤害，然后这些角色各弃置其装备区里的所有牌，"..
  "各弃置四张手牌，最后你翻面。",
}

shenfen:addEffect("active", {
  anim_type = "big",
  prompt = "#shenfen",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    if player:usedSkillTimes(shenfen.name, Player.HistoryPhase) == 0 then
      if player:getMark("@baonu") > 5 then
        return true
      end
      return (player:hasSkill("shinie") and player:usedSkillTimes("shinie", Player.HistoryTurn) == 0 and
        table.find(Fk:currentRoom().alive_players, function (p)
          return p ~= player and p.maxHp >= 6
        end))
    end
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if player:hasSkill("shinie") and player:usedSkillTimes("shinie", Player.HistoryTurn) == 0 then
      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return p.maxHp >= 6
      end)
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = "shinie",
        prompt = "#shinie-choose:::6",
        cancelable = player:getMark("@baonu") >= 6,
      })
      if #to > 0 then
        player:addSkillUseHistory("shinie", 1)
        player:broadcastSkillInvoke("shinie")
        room:notifySkillInvoked(player, "shinie", "offensive")
        room:changeMaxHp(to[1], -6)
      else
        room:removePlayerMark(player, "@baonu", 6)
      end
    else
      room:removePlayerMark(player, "@baonu", 6)
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = shenfen.name,
        }
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        p:throwAllCards("e", shenfen.name)
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:askToDiscard(p, {
          min_num = 4,
          max_num = 4,
          include_equip = false,
          skill_name = shenfen.name,
          cancelable = false,
        })
      end
    end
    if not player.dead then
      player:turnOver()
    end
  end
})

return shenfen
