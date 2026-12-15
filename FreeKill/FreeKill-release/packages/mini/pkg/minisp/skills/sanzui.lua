
local sanzui = fk.CreateSkill {
  name = "mini__sanzui",
  max_branches_use_time = {
    ["1"] = {
      [Player.HistoryGame] = 1,
    },
    ["2"] = {
      [Player.HistoryGame] = 1,
    },
    ["3"] = {
      [Player.HistoryGame] = 1,
    },
    ["active"] = {
      [Player.HistoryPhase] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["mini__sanzui"] = "三醉",
  [":mini__sanzui"] = "出牌阶段限一次或你受到伤害后，你可以将体力值调整至1~3中本局未选择过的一个值，根据此时体力值的颜色你可以执行对应项："..
  "绿色，摸四张牌；黄色，视为使用一张手牌中有的基本牌或普通锦囊牌（无次数限制）；"..
  "红色，令当前手牌中的【杀】能当做【杀】或【闪】使用或打出，且不计入手牌上限。",

  ["#mini__sanzui"] = "三醉：调整体力值并执行后续效果，或将“三醉”【杀】当【杀】使用",
  ["#mini__sanzui-active"] = "三醉：将体力值调整至%arg，然后根据体力颜色可以执行对应效果",
  ["#mini__sanzui-viewas"] = "三醉：将“三醉”【杀】当【杀】或【闪】使用或打出",
  ["#mini__sanzui-green"] = "三醉：你可以摸四张牌",
  ["#mini__sanzui-yellow"] = "三醉：你可以视为使用一张基本牌或普通锦囊牌（无次数限制）",
  ["#mini__sanzui-red"] = "三醉：你可以令当前手牌中的【杀】能当【杀】或【闪】使用或打出，且不计入手牌上限",
  ["@@mini__sanzui-inhand"] = "三醉",
  ["#mini__sanzui-invoke"] = "三醉：将体力值调整至你选择的值，然后根据体力颜色可以执行对应效果",

  ["$mini__sanzui1"] = "朝白暮红，我自流转，何须西风。",
  ["$mini__sanzui2"] = "色随流光转，花比人先醉。",
}

---@param p ServerPlayer
---@return "green" | "yellow" | "red"
local function getHpColor(p)
  local r = p.hp * 3
  return r > 2 * p.maxHp and "green" or r > p.maxHp and "yellow" or "red"
end

---@param player ServerPlayer
local function doSanzui(player, n)
  local room = player.room
  n = math.min(tonumber(n), player.maxHp) - player.hp
  if n ~= 0 then
    if n < 0 then
      room:broadcastPlaySound("./audio/system/losehp")
    end
    room:changeHp(player, n, nil, sanzui.name)
    if player.dead then return end
  end
  local color = getHpColor(player)
  if color == "green" then
    if room:askToSkillInvoke(player, {
      skill_name = sanzui.name,
      prompt = "#mini__sanzui-green",
    }) then
      player:drawCards(4, sanzui.name)
    end
  elseif color == "yellow" then
    local names = {}
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeBasic or card:isCommonTrick() then
        table.insertIfNeed(names, card.name)
      end
    end
    room:askToUseVirtualCard(player, {
      name = names,
      skill_name = sanzui.name,
      prompt = "#mini__sanzui-yellow",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
  elseif color == "red" and not player:isKongcheng() then
    if room:askToSkillInvoke(player, {
      skill_name = sanzui.name,
      prompt = "#mini__sanzui-red",
    }) then
      for _, id in ipairs(player:getCardIds("h")) do
        if Fk:getCardById(id).trueName == "slash" then
          room:setCardMark(Fk:getCardById(id), "@@mini__sanzui-inhand", 1)
        end
      end
    end
  end
end

sanzui:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = function(self, player, selected_cards)
    if #selected_cards == 1 or player.phase ~= Player.Play or Fk.currentResponsePattern ~= nil then
      return "#mini__sanzui-viewas"
    elseif table.contains({ "1", "2", "3" }, self.interaction.data) then
      return "#mini__sanzui-active:::"..self.interaction.data
    end
    return "#mini__sanzui"
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = "slash",
  },
  interaction_helper = function(self, player, selected_cards)
    if #selected_cards == 1 then
      local all_names = { "slash", "jink" }
      local names = player:getViewAsCardNames(sanzui.name, all_names)
      return UI.CardNameBox { choices = names, all_choices = all_names }
    else
      if player.phase == Player.Play and Fk.currentResponsePattern == nil and
        self.interaction.data == nil and sanzui:withinBranchTimesLimit(player, "active", Player.HistoryPhase) then
        local choices = table.filter({ "1", "2", "3" }, function (n)
          return sanzui:withinBranchTimesLimit(player, n, Player.HistoryGame)
        end)
        return UI.OptionBox { options = choices, all_options = { "1", "2", "3" } }
      end
    end
    return {}
  end,
  card_filter = function(self, player, to_select, selected, selected_targets)
    return not table.contains({ "1", "2", "3" }, self.interaction.data) and #selected == 0 and
      Fk:getCardById(to_select):getMark("@@mini__sanzui-inhand") > 0
  end,
  target_filter = Util.FalseFunc,
  feasible = function(self, player, selected, selected_cards)
    if table.contains({ "1", "2", "3" }, self.interaction.data) then
      return #selected_cards == 0
    end
    return false
  end,
  view_as = function(self, player, cards)
    if #cards == 1 and Fk.all_card_types[self.interaction.data] then
      return Fk:cloneCard(self.interaction.data, nil, nil, sanzui.name, cards)
    end
  end,
  on_use = function(self, room, effect, card, params)
    local player = effect.from
    if card then
      return ViewAsSkill:onUse(room, effect, card, params)
    else
      player:addSkillBranchUseHistory(sanzui.name, "active", 1)
      local n = self.interaction.data
      player:addSkillBranchUseHistory(sanzui.name, n, 1)
      doSanzui(player, n)
    end
  end,
  enabled_at_play = function (self, player)
    if table.find(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@mini__sanzui-inhand") > 0 and
        #player:getViewAsCardNames(sanzui.name, { "slash", "jink" }, { id }) > 0
    end) then
      return true
    else
      return sanzui:withinBranchTimesLimit(player, "active", Player.HistoryPhase)
    end
  end,
  enabled_at_response = function(self, player, response)
    return table.find(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@mini__sanzui-inhand") > 0 and
        #player:getViewAsCardNames(sanzui.name, { "slash", "jink" }, { id }) > 0
    end)
  end,
})

sanzui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(sanzui.name) and
      table.find({ "1", "2", "3" }, function (n)
        return sanzui:withinBranchTimesLimit(player, n, Player.HistoryGame)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = table.filter({ "1", "2", "3" }, function (n)
      return sanzui:withinBranchTimesLimit(player, n, Player.HistoryGame)
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "1", "2", "3" },
      skill_name = sanzui.name,
      prompt = "#mini__sanzui-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { history_branch = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doSanzui(player, event:getCostData(self).history_branch)
  end,
})

sanzui:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("@@mini__sanzui-inhand") > 0
  end,
})

return sanzui
