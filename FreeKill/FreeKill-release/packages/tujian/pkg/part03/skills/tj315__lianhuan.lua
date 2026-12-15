-- General: tj315__simahui (司马徽)  Skill: 连环
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianjie_lianhuan.lua (FreeKill community package, GPL-3.0)

local lianhuan = fk.CreateSkill {
  name = "tj315__lianhuan",
}

Fk:loadTranslationTable{
  ["tj315__lianhuan"] = "连环",
  [":tj315__lianhuan"] = "每回合限三次，你可以将一张梅花牌当作【铁索连环】使用或重铸。",
}

lianhuan:addEffect("active", {
  mute = true,
  prompt = "#lianhuan",
  card_num = 1,
  min_target_num = 0,
  times = function(self, player)
    return player.phase == Player.Play and 3 - player:usedSkillTimes(lianhuan.name, Player.HistoryTurn) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(lianhuan.name, Player.HistoryTurn) < 3
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).suit == Card.Club
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected_cards == 1 then
      local card = Fk:cloneCard("iron_chain")
      card:addSubcard(selected_cards[1])
      card.skillName = lianhuan.name
      return player:canUse(card) and card.skill:targetFilter(player, to_select, selected, selected_cards, card)
    end
  end,
  feasible = function (self, player, selected, selected_cards)
    if #selected_cards == 1 then
      if #selected == 0 then
        return table.contains(player:getCardIds("he"), selected_cards[1])
      else
        local card = Fk:cloneCard("iron_chain")
        card:addSubcard(selected_cards[1])
        card.skillName = lianhuan.name
        return card.skill:feasible(player, selected, {}, card)
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke(lianhuan.name)
    if #effect.tos == 0 then
      room:notifySkillInvoked(player, lianhuan.name, "drawcard")
      room:recastCard(effect.cards, player, lianhuan.name)
    else
      room:notifySkillInvoked(player, lianhuan.name, "control")
      room:sortByAction(effect.tos)
      room:useVirtualCard("iron_chain", effect.cards, player, effect.tos, lianhuan.name)
    end
  end,
})

-- 梅花牌：有未横置的敌人就当【铁索连环】连至多两名敌人（也解横置的友方），否则重铸
lianhuan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local card = Fk:cloneCard("iron_chain")
    card:addSubcard(id)
    card.skillName = self.skill_name
    local tos = {}
    if player:canUse(card) then
      for _, p in ipairs(ai.room.alive_players) do
        if #tos < 2 and player:canUseTo(card, p) and
          ((ai:isEnemy(p) and not p.chained) or (ai:isFriend(p) and p.chained)) then
          table.insert(tos, p)
        end
      end
    end
    if #tos > 0 then return { { id }, tos }, 30 * #tos end
    if table.contains(player:getCardIds("he"), id) then return { { id }, {} }, 5 end
    return nil
  end,
})

return lianhuan
