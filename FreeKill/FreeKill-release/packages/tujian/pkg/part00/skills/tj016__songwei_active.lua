-- General: 威曹丕 (tj016__weicaopi)
-- Skill: 颂威 (tj016__songwei) -- the part attached to other Wei characters
-- adapted from tenyear/pkg/tenyear_wei/skills/jiweic_active.lua (GPL-3.0)
local songwei_active = fk.CreateSkill {
  name = "tj016__songwei&",
}

Fk:loadTranslationTable{
  ["tj016__songwei&"] = "颂威",
  [":tj016__songwei&"] = "出牌阶段限一次，你可以令威曹丕重铸一张牌且其下次受到的该颜色的牌的伤害-1，然后其可以令你发动一次至多弃置3张牌的“典论”。",

  ["#tj016__songwei&"] = "颂威：令威曹丕重铸一张牌，其可以令你发动一次“典论”",
  ["#tj016__songwei-recast"] = "颂威：请重铸一张牌，你下次受到该颜色的牌的伤害-1",
  ["#tj016__songwei-invoke"] = "颂威：是否允许 %src 发动一次至多弃置3张牌的“典论”？",
  ["#tj016__songwei-dianlun"] = "典论：你可以弃置至多三张点数构成等差数列的手牌，然后摸等量的牌",
}

songwei_active:addEffect("active", {
  mute = true,
  prompt = "#tj016__songwei&",
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player.kingdom == "wei" and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p:hasSkill("tj016__songwei") and
          p:usedSkillTimes("tj016__songwei", Player.HistoryPhase) == 0
      end) ~= nil
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj016__songwei") and
      to_select:usedSkillTimes("tj016__songwei", Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    target:addSkillUseHistory("tj016__songwei", 1)
    room:notifySkillInvoked(target, "tj016__songwei", "support")
    if not target:isNude() then
      local cards = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = "tj016__songwei",
        prompt = "#tj016__songwei-recast",
        cancelable = false,
      })
      if #cards == 0 then
        cards = { table.random(target:getCardIds("he")) }
      end
      local color = Fk:getCardById(cards[1]):getColorString()
      room:recastCard(cards, target, "tj016__songwei")
      if target.dead then return end
      if color ~= "nocolor" then
        room:addTableMarkIfNeed(target, "@tj016__songwei", color)
      end
    end
    if target.dead or player.dead or player:isKongcheng() then return end
    if room:askToSkillInvoke(target, {
      skill_name = "tj016__songwei",
      prompt = "#tj016__songwei-invoke:" .. player.id,
    }) then
      room:doIndicate(target, { player })
      room:setPlayerMark(player, "tj016__dianlun_limited", 1)
      room:askToUseActiveSkill(player, {
        skill_name = "tj016__dianlun",
        prompt = "#tj016__songwei-dianlun",
        cancelable = true,
      })
      room:setPlayerMark(player, "tj016__dianlun_limited", 0)
    end
  end,
})

return songwei_active
