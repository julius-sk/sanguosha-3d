-- General: 满宠 (tj031__manchong) / Skill: 峻刑
-- original（参考 yj/pkg/yj2013/skills/junxing.lua 的主动技框架，GPL-3.0）；效果在 ../junxing_util.lua
-- 判断（待用户确认）：
--   * 「交给一张你的相同①花色或②类别或③字数的牌」＝交给你一张与你弃置的牌花色/类别/字数（任一未删除项）相同的牌；
--   * 对同一角色第二次发动时，不再询问交牌，直接由其选Ⓐ或Ⓑ；
--   * X＝本回合峻刑的发动次数（含本次，含「御策」引发的那次）；Ⓐ牌不够 X 张时弃置全部；
--   * 三项都被删除后，目标没有可交的牌，只能执行Ⓐ。
local J = require "packages.tujian.pkg.part12.junxing_util"

local junxing = fk.CreateSkill {
  name = "tj031__junxing",
}

Fk:loadTranslationTable{
  ["tj031__junxing"] = "峻刑",
  [":tj031__junxing"] = "出牌阶段限三次，你可以弃置一张牌，然后令一名其他角色交给一张你的相同①花色或②类别或③字数的牌,否则你令其执行选项Ⓐ且你随机删除①或②或③直到本回合结束。若你本回合对同一名角色第二次发动此技能，其选择执行Ⓐ或Ⓑ，然后本回合你不能选择此角色发动此技能。Ⓐ弃置X张牌并失去1点体力；Ⓑ翻面，然后摸X张牌。（X为此技能发动的次数）",

  ["#tj031__junxing"] = "峻刑：弃置一张牌并选择一名其他角色",
}

junxing:addEffect("active", {
  anim_type = "control",
  prompt = "#tj031__junxing",
  card_num = 1,
  target_num = 1,
  max_phase_use_time = 3,
  can_use = function(self, player)
    return player:usedSkillTimes(junxing.name, Player.HistoryPhase) < 3 and not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not J.banned(player, to_select)
  end,
  on_use = function(self, room, effect)
    J.resolve(effect.from, effect.tos[1], effect.cards[1])
  end,
})

-- AI：用最不值钱的牌（不用【桃】）峻刑牌最少的敌人；被峻刑时总交一张最不值钱的牌免罚；
-- 二选一时比较「弃 X 张并失去 1 点体力」与「翻面并摸 X 张」哪个对自己更好。
local U12 = require "packages.tujian.pkg.part12.p12_util"
junxing:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local fw, r, v = U12.aiForward(self, ai)
    if fw then return r, v end
    local player = ai.player
    local cards = table.filter(player:getCardIds("he"), function(id)
      local c = Fk:getCardById(id)
      return not player:prohibitDiscard(id) and c.trueName ~= "peach" and
        not (c.trueName == "jink" and player:getHandcardNum() <= 2)
    end)
    if #cards == 0 then return end
    local tos = table.filter(player.room.alive_players, function(p)
      return p ~= player and ai:isEnemy(p) and not J.banned(player, p)
    end)
    if #tos == 0 then return end
    table.sort(tos, function(a, b) return #a:getCardIds("he") < #b:getCardIds("he") end)
    local id = U12.aiCheapest(ai, cards, 1)[1]
    local val = ai:getBenefitOfEvents(function(logic) logic:loseHp(tos[1], 1, self.skill_name) end) / 2
    return { { id }, { tos[1] } }, val - 30
  end,
})
junxing:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return U12.aiCheapest(ai, cards, 1), 1
  end,
})
junxing:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player, choices = ai.player, ai.data[1]
    local x = 1
    for _, c in ipairs(choices) do x = tonumber(c:match(":::(%d+)")) or x end
    local a = ai:getBenefitOfEvents(function(logic) logic:loseHp(player, 1, self.skill_name) end) -
      40 * math.min(x, #player:getCardIds("he"))
    local b = ai:getBenefitOfEvents(function(logic)
      logic:turnOver(player)
      logic:drawCards(player, x, self.skill_name)
    end)
    for _, c in ipairs(choices) do
      if c:startsWith(a >= b and "tj031__junxing_A" or "tj031__junxing_B") then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return junxing
