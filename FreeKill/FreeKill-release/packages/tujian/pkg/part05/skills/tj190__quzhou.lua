-- 谋黄盖 (tj190__mouhuanggai) / 趋舟 (tj190__quzhou)
-- adapted from tenyear/pkg/tenyear_mou/skills/quzhou.lua (FreeKill community package, GPL-3.0)

local tj190__quzhou = fk.CreateSkill {
  name = "tj190__quzhou",
}

Fk:loadTranslationTable{
  ["tj190__quzhou"] = "趋舟",
  [":tj190__quzhou"] = "出牌阶段限一次，你可以亮出牌堆顶的一张牌然后若为【杀】，你可将其当作不限次数的火【杀】使用之；若不为【杀】，你选择一项：1.获得所有亮出的牌；2.再次亮牌（亮出牌张数不能超过存活人数）。",

  ["#tj190__quzhou"] = "趋舟：你可以亮出牌堆顶牌直到使用亮出的【杀】或选择获得亮出的牌",
  ["tj190__quzhou_gain"] = "获得此流程中亮出的所有牌",
  ["tj190__quzhou_reveal"] = "继续亮出牌堆顶一张牌，重复此流程",
  ["#tj190__quzhou-use"] = "趋舟：你可以将亮出的【杀】当不限次数的火【杀】使用",

}

tj190__quzhou:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj190__quzhou",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj190__quzhou.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = {}

    while #cards <= #room.alive_players do
      local ids = room:getNCards(1)
      room:turnOverCardsFromDrawPile(player, ids, tj190__quzhou.name)
      table.insertIfNeed(cards, ids[1])

      if Fk:getCardById(ids[1]).trueName == "slash" then
        -- may use it as a fire slash without times limit
        room:askToUseVirtualCard(player, {
          name = "fire__slash",
          subcards = ids,
          skill_name = tj190__quzhou.name,
          prompt = "#tj190__quzhou-use",
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
          cancelable = true,
        })
        break
      else
        local choices = { "tj190__quzhou_gain" }
        if #cards < #room.alive_players then
          table.insert(choices, "tj190__quzhou_reveal")
        end

        local choice = room:askToChoice(player, {
          choices = choices,
          skill_name = tj190__quzhou.name,
        })
        if choice == "tj190__quzhou_gain" then
          room:obtainCard(player, cards, true, fk.ReasonJustMove, player, tj190__quzhou.name)
          break
        end
      end
    end
    room:cleanProcessingArea(cards)
  end,
})

-- AI：出牌阶段总是发动（白拿牌或一张火【杀】）。
-- 技能里的 askToUseVirtualCard 也先找到这里（ai.data[1] == "virtual_viewas"）：挑收益最高的目标，没有正收益就不出。
tj190__quzhou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] ~= "virtual_viewas" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux then return aux:think(ai) end
        return nil
      end
      local card = Fk:cloneCard("fire__slash")
      card:addSubcards(ai.data[4].subcards or {})
      card.skillName = self.skill_name
      local best, best_val = nil, 0
      for _, p in ipairs(ai:getEnabledTargets()) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
      if not best then return nil end
      return { {}, { best } }, best_val
    end
    return {}, 100
  end,
})

-- 亮出的牌（在处理区）凑够两张就收下；继续亮若翻到【杀】，已亮出的牌就拿不到了
tj190__quzhou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj190__quzhou_reveal") and #ai.room.processing_area < 2 then
      return { "tj190__quzhou_reveal" }, 1
    end
    return { "tj190__quzhou_gain" }, 1
  end,
})

return tj190__quzhou
