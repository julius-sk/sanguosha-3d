-- General: 孟获 (tj381__menghuo) / 瘴泽④分发给其他角色的技能 (tj381__zhangze&)
-- original；分发技能的写法参考 shzl/pkg/wind/skills/huangtian_active.lua (GPL-3.0)
local zhangze_active = fk.CreateSkill {
  name = "tj381__zhangze&",
}

Fk:loadTranslationTable{
  ["tj381__zhangze&"] = "瘴泽",
  [":tj381__zhangze&"] = "出牌阶段限一次，若你在孟获的领域内，你可以展示至少两张基本牌，然后孟获可以随机获得其中至多等量张牌，然后你本回合手牌上限+1且本轮【毒】牌转化的牌对你无效。",

  ["#tj381__zhangze&"] = "瘴泽：展示至少两张基本手牌，孟获可以随机获得其中若干张；你本回合手牌上限+1，本轮【毒】转化的牌对你无效",
  ["#tj381__zhangze-owner"] = "瘴泽：选择一名拥有“瘴泽”的角色",
  ["#tj381__zhangze-take"] = "瘴泽：你可以随机获得 %dest 展示的牌中的至多%arg张",
  ["#tj381__zhangze-num"] = "瘴泽：随机获得几张？",
}

local D = require "packages.tujian.pkg.domain_util"
local MAIN = "tj381__zhangze"

---@param player Player
local function owners(player)
  return table.filter(Fk:currentRoom().alive_players, function(p)
    return p ~= player and p:hasSkill(MAIN) and D.inDomain(p, player, 2)
  end)
end

zhangze_active:addEffect("active", {
  mute = true,
  prompt = "#tj381__zhangze&",
  min_card_num = 2,
  max_card_num = 999,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(zhangze_active.name, Player.HistoryPhase) == 0 and #owners(player) > 0
  end,
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).type == Card.TypeBasic and table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local list = owners(player)
    if #list == 0 then return end
    local owner = list[1]
    if #list > 1 then
      owner = room:askToChoosePlayers(player, {
        targets = list,
        min_num = 1,
        max_num = 1,
        prompt = "#tj381__zhangze-owner",
        skill_name = MAIN,
        cancelable = false,
      })[1] or list[1]
    end
    room:notifySkillInvoked(owner, MAIN, "control")
    owner:broadcastSkillInvoke(MAIN)
    room:doIndicate(player, { owner })
    local cards = table.simpleClone(effect.cards)
    player:showCards(cards)
    cards = table.filter(cards, function(id) return table.contains(player:getCardIds("h"), id) end)
    if #cards > 0 and not owner.dead and room:askToSkillInvoke(owner, {
      skill_name = MAIN,
      prompt = "#tj381__zhangze-take::" .. player.id .. ":" .. #cards,
    }) then
      local n = #cards
      if n > 1 then
        n = room:askToNumber(owner, {
          skill_name = MAIN,
          prompt = "#tj381__zhangze-num",
          min = 1,
          max = #cards,
        }) or #cards
      end
      local got = table.random(cards, n)
      room:obtainCard(owner, got, true, fk.ReasonPrey, owner, MAIN)
    end
    if not player.dead then
      room:addPlayerMark(player, "tj381__zhangze_max-turn", 1)
      room:setPlayerMark(player, "@@tj381__zhangze_immune-round", 1)
    end
  end,
})

-- AI（领域内的其他角色）：只在孟获全是友方时发动（友方孟获的 AI 不拿友方的牌，白得手牌上限 +1 和本轮免疫【毒】转化牌）；
-- 展示最不值钱的两张非【毒】基本牌（【毒】被拿走会令自己失去体力）。
-- 本技能发动过程中孟获的「拿几张」、自己的「选哪个孟获」也会先找到这里，转交给对应的策略。
zhangze_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local list = owners(ai.player)
    if #list == 0 or table.find(list, function(p) return not ai:isFriend(p) end) then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).name ~= "es__poison"
    end)
    if #cards < 2 then return nil end
    ai:sortCards(cards, "keep_value")
    return { { cards[1], cards[2] }, {} }, 10
  end,
})

return zhangze_active
