local juao = fk.CreateSkill {
  name = "juao",
}

Fk:loadTranslationTable{
  ["juao"] = "倨傲",
  [":juao"] = "出牌阶段限一次，你可以弃置一张牌，视为对攻击范围内任意名其他角色使用一张【杀】或普通锦囊牌，"..
  "若如此做，此牌目标下次使用【杀】或普通锦囊牌必须指定你为目标，且无距离次数限制。",

  ["#juao"] = "倨傲：弃置一张牌，视为对攻击范围内任意名其他角色使用一张【杀】或普通锦囊牌",
  ["#juao-use"] = "倨傲：视为对攻击范围内任意名其他角色使用【%arg】",
  ["#juao-use2"] = "倨傲：视为对%dest使用【%arg】",
  ["@@juao"] = "倨傲",

  ["$juao1"] = "守户之犬效伶人姿态，徒增天下人笑耳。",
  ["$juao2"] = "子敬素称长者，今日却也学小儿做派？",
}

juao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#juao",
  card_num = 1,
  target_num = 0,
  max_phase_use_time = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local all_names = Fk:getAllCardNames("t")
    table.insert(all_names, 1, "slash")
    local names = {}
    all_names = table.filter(all_names, function(name)
      local card = Fk:cloneCard(name, nil, nil, juao.name)
      if not card.is_passive then
        local tos = card:getFixedTargets(player)
        if tos == nil or #tos > 1 or (#tos == 1 and tos[1] ~= player) then
          --这里不必检测对目标的合法性
          if player:canUse(card, { bypass_times = true }) then
            table.insert(names, name)
          end
          return true
        end
      end
    end)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  on_use = function(self, room, effect)
    local skillName = juao.name
    local player = effect.from
    room:throwCard(effect.cards, skillName, player, player)
    if player.dead then return end
    local card = Fk:cloneCard(effect.interaction_data, nil, nil, skillName)
    local card_skill = card:getSkill(player)
    if card_skill:getMinTargetNum(player) > 1 then
      --实测先提前确定攻击范围内的角色，后续不进行二次检测
      local tos = table.filter(room:getAlivePlayers(), function(p)
        return player:inMyAttackRange(p)
      end)
      for _, p in ipairs(tos) do
        if player.dead then break end
        if p:isAlive() then
          local use = room:askToUseVirtualCard(player, {
            name = card.name,
            skill_name = skillName,
            prompt = "#juao-use2::" .. p.id .. ":" .. card.name,
            cancelable = true,
            extra_data = {
              bypass_distances = true,
              exclusive_targets = { p.id },
              extraUse = true
            },
            skip = true
          })
          if use then
            room:addTableMarkIfNeed(p, "@@juao", player)
            room:useCard(use)
          end
        end
      end
    else
      local tos = table.filter(card:getAvailableTargets(player, { bypass_times = true, bypass_distances = true }), function(p)
        return player:inMyAttackRange(p)
      end)
      tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = #tos,
        targets = tos,
        skill_name = skillName,
        prompt = "#juao-use:::" .. card.name,
        cancelable = false,
      })
      if #tos > 0 then
        for _, p in ipairs(tos) do
          room:addTableMarkIfNeed(p, "@@juao", player)
        end
        room:useCard {
          from = player,
          card = card,
          tos = tos,
          extraUse = true,
        }
      end
    end
  end,
})

juao:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    if from and to and card and (card.trueName == "slash" or card:isCommonTrick()) then
      if from:getMark("@@juao") ~= 0 then
        --FIXME: 实际上只需要第一个目标选关羽即可，目前实现不了
        return card:getFixedTargets(from) == nil and not table.contains(from:getTableMark("@@juao"), to)
      end
    end
  end,
})

juao:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return card and to and (card.trueName == "slash" or card:isCommonTrick()) and
      table.contains(player:getTableMark("@@juao"), to)
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and (card.trueName == "slash" or card:isCommonTrick()) and
      table.contains(player:getTableMark("@@juao"), to)
  end,
})

--线上实测这部分是由关羽来发动的，会被无效，十分离谱
juao:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@juao") ~= 0 and (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    if table.hasIntersection(player:getTableMark("@@juao"), data.tos) then
      data.extraUse = true
    end
    player.room:setPlayerMark(player, "@@juao", 0)
  end,
})

return juao
