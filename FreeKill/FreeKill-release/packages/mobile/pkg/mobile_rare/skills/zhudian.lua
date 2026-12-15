local zhudian = fk.CreateSkill {
  name = "zhudian",
  related_skills = { "luocai" },
}

Fk:loadTranslationTable{
  ["zhudian"] = "筑殿",
  [":zhudian"] = "出牌阶段限一次，你可以选择至少一张点数不同的牌或一名角色的至少一张“筑殿”牌，" ..
  "将之重铸或置于一名角色的武将牌上（要求点数小于对应角色的所有“筑殿”牌），然后你摸其激活的效果数张牌；" ..
  "你的手牌上限和摸牌阶段摸牌数+X（X为场上〖罗材〗技能数）；<br />" ..
  "一名角色根据其“筑殿”牌数获得以下效果：<br />" ..
  "1.获得〖罗材〗；<br />" ..
  "5.〖罗材〗亮出牌数变为5；<br />" ..
  "9.〖罗材〗在其每轮首次受到伤害后也可发动；<br />" ..
  "13.你所在的阵营获得游戏胜利。",

  ["@[zhudian_pile]"] = "筑殿",
  ["#zhudian-active"] = "筑殿：你可以选择一项执行",
  ["zhudian_recast"] = "重铸自己牌或筑殿牌",
  ["zhudian_put"] = "放置筑殿牌",
  ["#zhudian_recast-choose"] = "筑殿：将1名角色的筑殿牌或你的牌用于重铸",
  ["#zhudian_pile-recast"] = "筑殿：请选择 %dest 的至少一张筑殿牌用于重铸",
  ["#zhudian_put-choose"] = "筑殿：请选择要放置的牌和角色",

  ["$zhudian1"] = "莫言成材无木，四海必有栋梁！",
  ["$zhudian2"] = "待吾灵机一动，构思便成矣。",
  ["$zhudian3"] = "不打肇始之基，怎建九层之台？",
  ["$zhudian4"] = "越还有构思，魏王尽可放心！",
  ["$zhudian5"] = "吾已思尽人巧，何须神斧天工？",
  ["$zhudian6"] = "借问天上宫阙，不知此景何间？",
}

Fk:addQmlMark{
  name = "zhudian_pile",
  how_to_show = function(name, value, p)
    if type(value) ~= "table" then return " " end
    return tostring(#value)
  end,
  qml = function(name, value, p)
    local zhudianCards = p:getPile("@[zhudian_pile]")
    table.sort(zhudianCards, function(a, b)
      return Fk:getCardById(a).number < Fk:getCardById(b).number
    end)
    return {
      uri = "LunarLtk.Pages.InfoPopups",
      name = "ViewPile",
      prop = {
        ids = zhudianCards
      },
    }
  end,
}

zhudian:addAuxActiveSkill("#zhudian_active", {
  expand_pile = function (self, player)
    if self.zhudianInteraction == "zhudian_recast" then
      return {}
    end

    local zhudianCards = {}
    table.forEach(Fk:currentRoom().alive_players, function(p)
      if #p:getPile("@[zhudian_pile]") > 0 then
        table.insertTable(zhudianCards, p:getPile("@[zhudian_pile]"))
      end
    end)

    return zhudianCards
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    if self.zhudianInteraction == "zhudian_recast" and #selected_targets > 0 then
      return false
    end

    if #selected > 0 then
      local firstChosen = selected[1]
      if table.contains(player:getCardIds("he"), firstChosen) then
        local toSelectCard = Fk:getCardById(to_select)
        return
          toSelectCard.number > 0 and
          table.contains(player:getCardIds("he"), to_select) and
          table.every(selected, function(id)
            return Fk:getCardById(id).number ~= toSelectCard.number
          end)
      else
        for _, p in ipairs(Fk:currentRoom().alive_players) do
          if table.contains(p:getPile("@[zhudian_pile]"), firstChosen) then
            return table.contains(p:getPile("@[zhudian_pile]"), to_select)
          end
        end
      end
    end

    return true
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected_cards > 0 and self.zhudianInteraction == "zhudian_put" then
      return table.every(to_select:getPile("@[zhudian_pile]"), function(id)
        return table.every(selected_cards, function(selectedId)
          return Fk:getCardById(selectedId).number < Fk:getCardById(id).number
        end)
      end)
    elseif #selected_cards == 0 and self.zhudianInteraction == "zhudian_recast" then
      return #selected == 0 and #to_select:getPile("@[zhudian_pile]") > 0
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if self.zhudianInteraction == "zhudian_put" then
      return #selected == 1 and #selected_cards > 0
    else
      return #selected == 1 or #selected_cards > 0
    end
  end,
})

zhudian:addEffect("active", {
  anim_type = "special",
  audio_index = { 1, 2 },
  prompt = "#zhudian-active",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  interaction = function (self, player)
    if
      not player:isNude() or
      table.find(Fk:currentRoom().alive_players, function(p)
        return #p:getPile("@[zhudian_pile]") > 0
      end)
    then
      return UI.ComboBox { choices = { "zhudian_recast", "zhudian_put" } }
    end
  end,
  on_use = function (self, room, effect)
    ---@type string
    local skillName = zhudian.name
    local player = effect.from
    local choice = self.interaction.data

    ---@param target Player|ServerPlayer
    local drawCardsByLuoCaiLevel = function (target)
      if not (player:isAlive() and target:isAlive()) then
        return
      end

      local zhudianNum = #target:getPile("@[zhudian_pile]")
      local drawNum = 0
      for _, toJudge in ipairs({ 1, 5, 9, 13 }) do
        if zhudianNum >= toJudge then
          drawNum = drawNum + 1
        else
          break
        end
      end

      player:drawCards(drawNum, skillName)
    end

    if choice == "zhudian_recast" then
      local cardsAvailable = player:getCardIds("he")
      table.forEach(room.alive_players, function(p)
        if #p:getPile("@[zhudian_pile]") > 0 then
          table.insertTable(cardsAvailable, p:getPile("@[zhudian_pile]"))
        end
      end)
      if #cardsAvailable == 0 then
        return false
      end

      local _, dat = room:askToUseActiveSkill(
        player,
        {
          skill_name = "#zhudian_active",
          cancelable = false,
          extra_data = { zhudianInteraction = choice },
          prompt = "#zhudian_recast-choose",
        }
      )

      if type(dat) == "table" and #(dat.targets or {}) > 0 then
        local to = dat.targets[1]
        local zhudianCards = to:getPile("@[zhudian_pile]")
        local ids = room:askToChooseCards(
          player,
          {
            target = to,
            flag = { card_data = { { skillName, zhudianCards } } },
            min = 1,
            max = #zhudianCards,
            skill_name = skillName,
            prompt = "#zhudian_pile-recast::" .. to.id,
          }
        )

        dat.cards = ids
      end

      if #((dat or {}).cards or {}) == 0 then
        dat = { cards = table.random(cardsAvailable, 1) }
      end

      if dat and #(dat.cards or {}) > 0 then
        local to = room:getCardOwner(dat.cards[1])

        if to then
          if to == player then
            room:recastCard(dat.cards, player, skillName)
          else
            room:moveCardTo(dat.cards, Card.DiscardPile, nil, fk.ReasonRecast, skillName, nil, true, player)
            if player:isAlive() then
              player:drawCards(#dat.cards, skillName)
            end
          end

          drawCardsByLuoCaiLevel(to)
        end
      end
    else
      local _, dat = room:askToUseActiveSkill(
        player,
        {
          skill_name = "#zhudian_active",
          cancelable = false,
          extra_data = { zhudianInteraction = choice },
          prompt = "#zhudian_put-choose",
        }
      )

      if dat and #(dat.targets or {}) > 0 and #(dat.cards or {}) > 0 then
        local to = dat.targets[1]
        to:addToPile("@[zhudian_pile]", dat.cards, true, skillName, player)

        local zhudianNum = #to:getPile("@[zhudian_pile]")
        if zhudianNum > 8 then
          player:broadcastSkillInvoke(skillName, 5)
        elseif zhudianNum > 4 then
          player:broadcastSkillInvoke(skillName, 4)
        end

        drawCardsByLuoCaiLevel(to)
      end
    end
  end,
})

zhudian:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  audio_index = 3,
  can_trigger = function (self, event, target, player, data)
    return
      target == player and
      player:hasSkill(zhudian.name) and
      table.find(player.room.alive_players, function(p)
        return p:hasSkill("luocai", true)
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.n = data.n + #table.filter(player.room.alive_players, function(p)
      return p:hasSkill("luocai", true)
    end)
  end,
})

zhudian:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(zhudian.name) then
      return #table.filter(Fk:currentRoom().alive_players, function(p)
        return p:hasSkill("luocai", true)
      end)
    end
  end,
})

zhudian:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  priority = 10,
  can_trigger = function (self, event, target, player, data)
    return table.find(data, function(move)
      return
        (
          move.to == player and
          move.specialName == "@[zhudian_pile]" and
          (
            not player:hasSkill("luocai", true, true) and
            #player:getPile("@[zhudian_pile]") > 0
          ) or
          #player:getPile("@[zhudian_pile]") > 12
        ) or
        (
          move.from == player and
          table.find(move.moveInfo, function(info)
            return info.fromSpecialName == "@[zhudian_pile]"
          end) and
          player:hasSkill("luocai", true, true) and
          #player:getPile("@[zhudian_pile]") == 0
        )
    end)
  end,
  on_use = function (self, event, target, player, data)
    local handler = "luocai"
    local zhudianCards = player:getPile("@[zhudian_pile]")
    if #zhudianCards == 0 then
      handler = "-" .. handler
    end
    player.room:handleAddLoseSkills(player, handler)

    if #zhudianCards >= 13 then
      player:broadcastSkillInvoke(zhudian.name, 6)
      player.room:gameOver(player:getFriends(true, true))
    end
  end,
})

zhudian:addLoseEffect(function (self, player)
  local room = player.room
  table.forEach(room:getAlivePlayers(), function(p)
    if #player:getPile("@[zhudian_pile]") > 0 then
      room:moveCardTo(
        player:getPile("@[zhudian_pile]"),
        Card.DiscardPile,
        nil,
        fk.ReasonPutIntoDiscardPile,
        zhudian.name,
        nil,
        true,
        player
      )
    end
  end)
end)

return zhudian
