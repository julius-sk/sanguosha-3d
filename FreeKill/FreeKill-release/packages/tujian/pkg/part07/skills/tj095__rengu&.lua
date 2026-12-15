-- General: 威刘备 (tj095__weiliubei) / Skill: 仁毂 (tj095__rengu) 的分发技能
-- adapted from tenyear/pkg/tenyear_wei/skills/rengou_active.lua (FreeKill community package, GPL-3.0)
local tj095__rengu_active = fk.CreateSkill{
  name = "tj095__rengu&",
}

Fk:loadTranslationTable{
  ["tj095__rengu&"] = "仁毂",
  [":tj095__rengu&"] = "你可以弃置1张牌并令威刘备回复1点体力，然后其可以令你发动一次至多摸2张牌的〖烈骧〗。",

  ["#tj095__rengu&"] = "仁毂：弃置一张牌并令威刘备回复1点体力，其可以令你发动一次“烈骧”",
  ["#tj095__rengu-invoke"] = "仁毂：是否允许 %src 发动一次“烈骧”？",
}

tj095__rengu_active:addEffect("active", {
  mute = true,
  prompt = "#tj095__rengu&",
  card_num = 1,
  target_num = 1,
  can_use = function (self, player)
    return player.kingdom == "shu" and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p:hasSkill("tj095__rengu") and p:usedSkillTimes("tj095__rengu", Player.HistoryPhase) == 0
      end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return to_select:hasSkill("tj095__rengu") and to_select:usedSkillTimes("tj095__rengu", Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    target:addSkillUseHistory("tj095__rengu", 1)
    target:broadcastSkillInvoke("tj095__rengu")
    room:notifySkillInvoked(target, "tj095__rengu", "support")
    room:throwCard(effect.cards, "tj095__rengu", player, player)
    if target.dead then return end
    room:recover{
      who = target,
      num = 1,
      recoverBy = player,
      skillName = "tj095__rengu",
    }
    if player.dead or target.dead then return end
    if room:askToSkillInvoke(target, {
      skill_name = "tj095__rengu",
      prompt = "#tj095__rengu-invoke:"..player.id,
    }) then
      room:doIndicate(target, { player })
      room:setPlayerMark(player, "tj095__rengu-tmp", 1)
      room:askToUseActiveSkill(player, {
        skill_name = "tj095__liexiang",
        prompt = "#tj095__liexiang:::"..math.min(#room.players, 2),
      })
      room:setPlayerMark(player, "tj095__rengu-tmp", 0)
    end
  end,
})

-- AI (batch3): heal a wounded friendly 威刘备 with the cheapest card; forwards the borrowed 烈骧 panel.
tj095__rengu_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local to = table.find(ai.room.alive_players, function(p)
      return p ~= player and p:hasSkill("tj095__rengu") and p:usedSkillTimes("tj095__rengu", Player.HistoryPhase) == 0 and
        p:isWounded() and ai:isFriend(p)
    end)
    local cards = table.filter(player:getCardIds("he"), function(id) return not player:prohibitDiscard(id) end)
    if not to or #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, { to } }, 150
  end,
})

return tj095__rengu_active
