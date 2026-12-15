
local guanshi = fk.CreateSkill({
  name = "ol__guanshi",
  max_branches_use_time = function(self, player)
    local ret = {
      use = {
        [Player.HistoryRound] = player:getMark("@ol__yinyi"),
      },
      fish = {
        [Player.HistoryPhase] = 1,
      }
    }
    for i = 1, #player:getHandlyIds() do
      ret["num"..i] = {
        [Player.HistoryRound] = 1,
      }
    end
    return ret
  end,
})

Fk:loadTranslationTable{
  ["ol__guanshi"] = "观世",
  [":ol__guanshi"] = "每轮限X次（X为“逸”的数量），你可以将至少一张手牌（需与本轮已用过牌数均不同）当作本轮未以此法使用过的基本牌或普通锦囊牌使用。"..
  "出牌阶段限一次，你可以进行一次“钓鱼”，根据钓到的鱼数，将等量个随机下列标记添加至随机手牌：甲：不可响应；乙：伤害+1；丙：回复+1。"..
  "当多张具有“观世”标记的牌被当作一张牌使用时，执行全部“观世”标记的效果。",

  ["#ol__guanshi"] = "观世：将至少一张手牌当基本牌或普通锦囊牌使用，或“钓鱼”",
  ["#ol__guanshi-fish"] = "观世：钓鱼！",
  ["#ol__guanshi-use"] = "观世：将至少一张手牌当基本牌或普通锦囊牌使用",
  ["ol__guanshi_fish"] = "钓鱼",
  ["@@ol__guanshi_disresponsive-inhand"] = "不可响应",
  ["@@ol__guanshi_damage-inhand"] = "伤害+1",
  ["@@ol__guanshi_recover-inhand"] = "回复+1",

  ["$ol__guanshi1"] = "",
  ["$ol__guanshi2"] = "",
}

guanshi:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = function(self, player, selected_cards)
    if player.phase == Player.Play and Fk.currentResponsePattern == nil then
      return "#ol__guanshi"
    elseif self.interaction.data == "ol__guanshi_fish" then
      return "#ol__guanshi-fish"
    else
      return "#ol__guanshi-use"
    end
  end,
  interaction = function(self, player)
    local choices, all_choices = {}, {}
    if player.phase == Player.Play and Fk.currentResponsePattern == nil and
      guanshi:withinBranchTimesLimit(player, "fish", Player.HistoryPhase) then
      table.insert(choices, "ol__guanshi_fish")
      table.insert(all_choices, "ol__guanshi_fish")
    end
    if #player:getHandlyIds() > 0 and
      guanshi:withinBranchTimesLimit(player, "use", Player.HistoryRound) then
      local all_names = Fk:getAllCardNames("bt")
      table.insertTable(all_choices, all_names)
      table.insertTable(choices, player:getViewAsCardNames(guanshi.name, all_names, nil, player:getTableMark("ol__guanshi-round")))
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = function (self, player, to_select, selected)
    return self.interaction.data and self.interaction.data ~= "ol__guanshi_fish" and
      table.contains(player:getHandlyIds(), to_select)
  end,
  target_filter = Util.FalseFunc,
  feasible = function(self, player, selected, selected_cards)
    if self.interaction.data == "ol__guanshi_fish" then
      return #selected_cards == 0
    else
      return #selected_cards > 0 and guanshi:withinBranchTimesLimit(player, "num"..#selected_cards, Player.HistoryRound)
    end
  end,
  view_as = function(self, player, cards)
    if self.interaction.data == "ol__guanshi_fish" then
      return nil
    elseif self.interaction.data and #cards > 0 and
      guanshi:withinBranchTimesLimit(player, "num"..#cards, Player.HistoryRound) then
      local card = Fk:cloneCard(self.interaction.data)
      card:addSubcards(cards)
      card.skillName = guanshi.name
      return card
    end
  end,
  on_use = function (self, room, effect, card, params)
    local player = effect.from
    if card then
      player:addSkillBranchUseHistory(guanshi.name, "use", 1)
      player:addSkillBranchUseHistory(guanshi.name, "num"..#Card:getIdList(card), 1)
      room:addTableMark(player, "ol__guanshi-round", card.trueName)
      return ViewAsSkill:onUse(room, effect, card, params)
    else
      player:addSkillBranchUseHistory(guanshi.name, "fish", 1)
      local cards = room:tableRandomPick(player:getCardIds("h"), 3)
      for _, id in ipairs(cards) do
        local suffix = room:tableRandomPick({ "disresponsive", "damage", "recover" })
        room:setCardMark(Fk:getCardById(id), "@@ol__guanshi_"..suffix.."-inhand", 1)
      end
    end
  end,
  enabled_at_response = function (self, player, response)
    return #player:getHandlyIds() > 0 and
      guanshi:withinBranchTimesLimit(player, "use", Player.HistoryRound)
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and
      guanshi:withinBranchTimesLimit(player, "use", Player.HistoryRound) and
      not table.contains(player:getTableMark("ol__guanshi-round"), "nullification")
  end,
})

guanshi:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    if target == player and data.subcardsFromInfo then
      for _, info in ipairs(data.subcardsFromInfo) do
        local yes = false
        for _, suffix in ipairs({ "disresponsive", "damage", "recover" }) do
          if info.beforeCard:getMark("@@ol__guanshi_"..suffix.."-inhand") > 0 then
            yes = true
            break
          end
        end
        if not yes then return end
      end
      return true
    end
  end,
  on_refresh = function (self, event, target, player, data)
    for _, suffix in ipairs({ "disresponsive", "damage", "recover" }) do
      for _, mark in ipairs(data:getMark("@@ol__guanshi_"..suffix.."-inhand")) do
        if mark > 0 then
          if suffix == "disresponsive" then
            data:setDisresponsive()
          elseif suffix == "damage" then
            data.additionalDamage = (data.additionalDamage or 0) + 1
          elseif suffix == "recover" then
            data.additionalRecover = (data.additionalRecover or 0) + 1
          end
        end
      end
    end
  end,
})

return guanshi
