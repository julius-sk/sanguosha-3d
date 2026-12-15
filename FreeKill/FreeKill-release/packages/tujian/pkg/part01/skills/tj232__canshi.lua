-- General: tj232__jiesunhao (界孙皓)  Skill: tj232__canshi (残蚀)
-- adapted from tenyear/pkg/tenyear_huicui/skills/canshi.lua (GPL-3.0)
local canshi = fk.CreateSkill {
  name = "tj232__canshi",
}

Fk:loadTranslationTable {
  ["tj232__canshi"] = "残蚀",
  [":tj232__canshi"] = "摸牌阶段，你可以多摸X张牌（X为已受伤的角色数），然后当你本回合使用【杀】或普通锦囊牌时，你弃置一张牌。",

}

canshi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(canshi.name) and
        table.find(player.room.alive_players, function(p)
          return p:isWounded() or (player:hasSkill("tj232__guiming") and p.kingdom == "wu" and p ~= player)
        end)
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + #table.filter(player.room.alive_players, function(p)
      return p:isWounded() or (player:hasSkill("tj232__guiming") and p.kingdom == "wu" and p ~= player)
    end)
  end,
})
canshi:addEffect(fk.CardUsing, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and (data.card.trueName == "slash" or data.card:isCommonTrick()) and
        player:usedSkillTimes(canshi.name, Player.HistoryTurn) > 0 and
        not player:isNude() and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = canshi.name,
      cancelable = false,
    })
  end,
})

-- AI：多摸 X 张，但本回合每用一张【杀】/普通锦囊要弃一张牌。X >= 2 时发动；X = 1 时只在手里杀/锦囊不多于一张时发动。
-- 被迫弃牌时弃最不值钱的。
canshi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local x = #table.filter(ai.room.alive_players, function(p)
      return p:isWounded() or (player:hasSkill("tj232__guiming") and p.kingdom == "wu" and p ~= player)
    end)
    if x >= 2 then return true end
    local n = #table.filter(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" or c:isCommonTrick()
    end)
    return x == 1 and n <= 1
  end,
})
canshi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.min_num or 1) + 1), 0
  end,
})

return canshi
