
local xiangzhi = fk.CreateSkill{
  name = "xiangzhi",
  max_branches_use_time = {
    ["disresponsive"] = {
      [Player.HistoryRound] = 1,
    },
    ["add"] = {
      [Player.HistoryRound] = 1,
    },
    ["extra"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["xiangzhi"] = "襄智",
  [":xiangzhi"] = "每轮开始时，你可以观看一名角色的手牌。若如此做，其本轮使用普通锦囊牌指定目标时，你可以选择本轮未选择过的一项："..
  "1.令此牌不可被响应；2.为此牌增加一个目标；3.令此牌对其中一个目标额外结算一次。",

  ["@[chara]xiangzhi-round"] = "襄智",

  ["#xiangzhi-choose"] = "襄智：观看一名角色的手牌，其本轮使用锦囊时你可以执行一项",
  ["#xiangzhi-choice"] = "襄智：%dest 使用%arg，你可以选择一项",
  ["xiangzhi_disresponsive"] = "此牌不可响应",
  ["xiangzhi_add"] = "增加一个目标",
  ["xiangzhi_extra"] = "对一个目标额外结算一次",

  ["$xiangzhi1"] = "",
  ["$xiangzhi2"] = "",
}

xiangzhi:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiangzhi.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#xiangzhi-choose",
      skill_name = xiangzhi.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "@[chara]xiangzhi-round", to.id)
    if to ~= player and not to:isKongcheng() then
      room:viewCards(player, {
        cards = to:getCardIds("h"),
        skill_name = xiangzhi.name,
        prompt = "$ViewCardsFrom:" .. to.id,
      })
    end
  end,
})

xiangzhi:addAuxActiveSkill("#xiangzhi_active", {
  card_num = 0,
  min_target_num = 0,
  max_target_num = 1,
  interaction = function (self, player)
    local all_choices = { "xiangzhi_disresponsive", "xiangzhi_add", "xiangzhi_extra" }
    local choices = {}
    for _, choice in ipairs({ "disresponsive", "add", "extra" }) do
      if xiangzhi:withinBranchTimesLimit(player, choice, Player.HistoryRound) then
        table.insert(choices, "xiangzhi_"..choice)
      end
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "xiangzhi_disresponsive" then
      return false
    elseif #selected == 0 then
      if self.interaction.data == "xiangzhi_add" then
        return table.contains(self.extra, to_select)
      elseif self.interaction.data == "xiangzhi_extra" then
        return table.contains(self.tos, to_select)
      end
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data == "xiangzhi_disresponsive" then
      return #selected == 0
    else
      return #selected == 1
    end
  end,
})

xiangzhi:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(xiangzhi.name) and
      data.card:isCommonTrick() and data.firstTarget and
      player:getMark("@[chara]xiangzhi-round") == target.id then
      if xiangzhi:withinBranchTimesLimit(player, "disresponsive", Player.HistoryRound) then
        return true
      end
      if xiangzhi:withinBranchTimesLimit(player, "add", Player.HistoryRound) then
        if #data:getExtraTargets({ bypass_distances = true }) > 0 then
          return true
        end
      end
      if xiangzhi:withinBranchTimesLimit(player, "extra", Player.HistoryRound) then
        if table.find(data.use.tos, function (p)
          return not p.dead
        end) then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#xiangzhi_active",
      prompt = "#xiangzhi-choice::"..target.id..":"..data.card:toLogString(),
      extra_data = {
        extra = data:getExtraTargets({ bypass_distances = true }),
        tos = data.use.tos,
      },
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = string.split(event:getCostData(self).choice, "_")[2]
    player:addSkillBranchUseHistory(xiangzhi.name, choice, 1)
    if choice == "disresponsive" then
      data:setDisresponsive(room.players)
    elseif choice == "add" then
      data:addTarget(to)
    elseif choice == "extra" then
      data.use.additionalEffectToPlayer = data.use.additionalEffectToPlayer or {}
      data.use.additionalEffectToPlayer[to] = (data.use.additionalEffectToPlayer[to] or 0) + 1
    end
  end,
})

return xiangzhi
