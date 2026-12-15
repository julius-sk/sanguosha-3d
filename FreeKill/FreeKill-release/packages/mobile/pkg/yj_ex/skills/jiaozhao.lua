local jiaozhao = fk.CreateSkill {
  name = "m_ex__jiaozhao",
  attached_skill_name = "m_ex__jiaozhao&",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryPhase] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable {
  ["m_ex__jiaozhao"] = "矫诏",
  [":m_ex__jiaozhao"] = "出牌阶段每名角色限一次，你可以展示一名距离1以内的角色一张手牌，并声明一个基本牌或普通锦囊牌牌名，"..
  "你下次对其发动此技能前，其可以将之当声明的牌使用（不能对其或本轮已成为过“矫诏”牌目标的角色使用）。",

  ["#m_ex__jiaozhao"] = "矫诏：选择一项执行",
  ["m_ex__jiaozhao_active"] = "声明矫诏牌",
  ["m_ex__jiaozhao_viewas"] = "使用矫诏牌",
  ["#m_ex__jiaozhao-active"] = "矫诏：展示一名角色一张手牌并声明一个牌名，其可以将之当声明的牌使用",
  ["#m_ex__jiaozhao-viewas"] = "矫诏：将“矫诏”牌当【%arg】使用",
  ["#m_ex__jiaozhao-choice"] = "矫诏：选择为 %dest 声明的牌，其可以将之当声明的牌使用",
  ["@@m_ex__jiaozhao-inhand"] = "矫诏",
  ["@m_ex__jiaozhao"] = "矫诏",

  ["$m_ex__jiaozhao1"] = "卿若念明帝旧恩，自明此诏真意。",
  ["$m_ex__jiaozhao2"] = "卿等奉诏而行，可延大魏正统。",
}

local U = require "packages.utility.utility"

jiaozhao:addEffect("viewas", {
  anim_type = "control",
  pattern = ".",
  prompt = function(self, player, selected_cards)
    if self.interaction.data == "m_ex__jiaozhao_active" then
      return "#m_ex__jiaozhao-active"
    elseif self.interaction.data == nil and player.phase == Player.Play and Fk.currentResponsePattern == nil then
      return "#m_ex__jiaozhao"
    else
      return "#m_ex__jiaozhao-viewas:::" .. player:getMark("@m_ex__jiaozhao")
    end
  end,
  fix_targets = function(self, player, selected_cards, card, extra_data)
    if self.interaction.data == nil then return {} end
    if self.interaction.data == "m_ex__jiaozhao_active" then return nil end
    return ViewAsSkill.fixTargets(self, player, selected_cards, card, extra_data)
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  interaction_helper = function(self, player)
    if player.phase == Player.Play and Fk.currentResponsePattern == nil then
      if self.interaction.data == nil then
        local choices = { "m_ex__jiaozhao_active" }
        local name = player:getMark("@m_ex__jiaozhao")
        if name ~= 0 and Fk.all_card_types[name] and not Fk.all_card_types[name].is_passive then
          choices = { "m_ex__jiaozhao_active", "m_ex__jiaozhao_viewas" }
        end
        local op_spec = {   ---@class OptionBoxParams
          options = choices,
          all_options = { "m_ex__jiaozhao_active", "m_ex__jiaozhao_viewas" }
        }
        return UI.OptionBox(op_spec)
      end
      return {}
    end
  end,
  card_filter = function(self, player, to_select, selected, selected_targets)
    if (self.interaction.data == "m_ex__jiaozhao_viewas" or Fk.currentResponsePattern) and #selected == 0 and
      Fk:getCardById(to_select, true):getMark("@@m_ex__jiaozhao-inhand") ~= 0 then
      --因为有interaction_helper，不能直接使用ViewAsSkill.cardFilter(self, player, to_select, selected, selected_targets)
      local card = self:viewAs(player, { to_select })
      return card and player:canUseOrResponseInCurrent(card)
    end
  end,
  target_filter = function(self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "m_ex__jiaozhao_active" then
      return #selected == 0 and player:compareDistance(to_select, 1, "<=") and not to_select:isKongcheng() and
        jiaozhao:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryPhase)
    else
      return false
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    return #selected + #selected_cards == 1
  end,
  view_as = function(self, player, cards)
    if #cards == 1 then
      local name = player:getMark("@m_ex__jiaozhao")
      if name ~= 0 and Fk.all_card_types[name] then
        return Fk:cloneCard(name, nil, nil, jiaozhao.name, cards)
      end
    end
  end,
  on_use = function(self, room, effect, card, params)
    local player = effect.from
    if card then
      return ViewAsSkill:onUse(room, effect, card, params)
    else
      local target = effect.tos[1]
      player:addSkillBranchUseHistory(jiaozhao.name, tostring(target.id), 1)
      if player.dead or target:isKongcheng() then return end
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "h",
        skill_name = jiaozhao.name,
      })
      room:showCards(id, target, player)
      if player.dead or not table.contains(target:getCardIds("h"), id) then return end
      local choice = U.askForChooseCardNames(room, player, Fk:getAllCardNames("bt"), 1, 1, jiaozhao.name,
        "#m_ex__jiaozhao-choice::"..target.id)[1]
      room:sendLog{
        type = "#Choice",
        from = player.id,
        arg = choice,
        toast = true,
      }
      room:clearHandMark(target, "@@m_ex__jiaozhao-inhand")
      room:setCardMark(Fk:getCardById(id, true), "@@m_ex__jiaozhao-inhand", 1)
      room:setPlayerMark(target, "@m_ex__jiaozhao", choice)
    end
  end,
  enabled_at_response = function(self, player, response)
    if not response then
      local name = player:getMark("@m_ex__jiaozhao")
      return name ~= 0 and Exppattern:Parse(Fk.currentResponsePattern):matchExp(name)
    end
  end,
  enabled_at_nullification = function(self, player, data)
    return player:getMark("@m_ex__jiaozhao") == "nullification"
  end,
})

jiaozhao:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@m_ex__jiaozhao") ~= 0 and table.every(player:getCardIds("h"), function(id)
      return Fk:getCardById(id, true):getMark("@@m_ex__jiaozhao-inhand") == 0
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@m_ex__jiaozhao", 0)
  end,
})

jiaozhao:addEffect(fk.TargetConfirmed, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, jiaozhao.name)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "m_ex__jiaozhao-round", 1)
  end,
})

jiaozhao:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and table.contains(card.skillNames, jiaozhao.name) and to and
      (from == to or to:getMark("m_ex__jiaozhao-round") > 0)
  end,
})

--TODO: 应当改为通用逻辑
jiaozhao:addEffect("targetmod", {
  target_tip_func = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if card and table.contains(card.skillNames, jiaozhao.name) then
      local tos = card:getFixedTargets(player, extra_data)
      if tos then
        if not table.contains(tos, to_select) then return end
      else
        if not card:getSkill(player):modTargetFilter(player, to_select, {}, card, extra_data) then return end
      end
      local tips = {}
      if to_select == player or to_select:getMark("m_ex__jiaozhao-round") > 0 then
        table.insert(tips, { content = "protected_by:::" .. jiaozhao.name, type = "warning" })
      end
      return tips
    end
  end
})

Fk:loadTranslationTable {
  ["protected_by"] = "受%arg技能保护",
}

jiaozhao:addLoseEffect(function(self, player, is_death)
  local room = player.room
  if table.every(room.alive_players, function(p)
    return not p:hasSkill(jiaozhao.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      room:clearHandMark(p, "@@m_ex__jiaozhao-inhand")
      room:setPlayerMark(p, "@m_ex__jiaozhao", 0)
      room:setPlayerMark(p, "m_ex__jiaozhao-round", 0)
    end
  end
end)

return jiaozhao
