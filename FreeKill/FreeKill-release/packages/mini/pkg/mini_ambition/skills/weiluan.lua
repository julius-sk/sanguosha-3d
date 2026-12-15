local weiluan = fk.CreateSkill {
  name = "weiluanf",
  dynamic_desc = function(self, player)
    local weiluanRemoved = player:getTableMark("weiluanf_removed-noclear")
    if #weiluanRemoved == 4 then
      return "dummyskill"
    elseif #weiluanRemoved > 0 then
      local str = {}
      for _, effect in ipairs({ "weiluanf_draw", "weiluanf_hand", "weiluanf_slash", "weiluanf_range" }) do
        if table.contains(weiluanRemoved, effect) then
          table.insert(str, "<s>" .. Fk:translate(effect) .. "</s>")
        else
          table.insert(str, Fk:translate(effect))
        end
      end
      return "weiluanf_inner:" .. table.concat(str, "、") .. ":" .. (#weiluanRemoved + 1)
    end
  end,
}

Fk:loadTranslationTable{
  ["weiluanf"] = "危鸾",
  [":weiluanf"] = "每轮开始时，你可以将摸牌阶段摸牌数、手牌上限、使用【杀】的次数上限、攻击范围的+1值分配给你和一名其他角色直到本轮结束。" ..
  "若你与其各自的总加值不相等，则各失去1点体力。",

  [":weiluanf_inner"] = "每轮开始时，你可以将{1}的+{2}值分配给你和一名其他角色直到本轮结束。" ..
  "若你与其各自的总加值不相等，则各失去1点体力。",

  ["#weiluanf-choose"] = "危鸾：你可选择一名其他角色，然后将“危鸾”效果分配给你或该角色",
  ["weiluanf_draw"] = "摸牌阶段摸牌数",
  ["weiluanf_hand"] = "手牌上限",
  ["weiluanf_slash"] = "使用【杀】的次数上限",
  ["weiluanf_range"] = "攻击范围",
  ["weiluanf_draw_option"] = "摸牌阶段摸牌数+%arg",
  ["weiluanf_hand_option"] = "手牌上限+%arg",
  ["weiluanf_slash_option"] = "使用【杀】的次数上限+%arg",
  ["weiluanf_range_option"] = "攻击范围+%arg",
  ["#weiluanf-allocate"] = "危鸾：选择任意项分配给自己，其余项分配给%dest，二者分配数值不同你失去体力",
  ["@weiluanf_draw-round-noclear"] = "危鸾 摸+",
  ["@weiluanf_hand-round-noclear"] = "危鸾 上限+",
  ["@weiluanf_slash-round-noclear"] = "危鸾 杀+",
  ["@weiluanf_range-round-noclear"] = "危鸾 范围+",

  ["$weiluanf1"] = "对镜独怜孤影，已是惊弓之鸾。",
  ["$weiluanf2"] = "深宫已觉危寒，终日战战兢兢。",
}

weiluan:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(weiluan.name) and
      #player:getTableMark("weiluanf_removed-noclear") < 4 and
      table.find(player.room.alive_players, function(p) return p ~= player end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = weiluan.name,
        prompt = "#weiluanf-choose",
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local weiluanEffectList = table.filter(
      {
        "weiluanf_draw_option",
        "weiluanf_hand_option",
        "weiluanf_slash_option",
        "weiluanf_range_option",
      },
      function(effect)
        return not table.contains(
          player:getTableMark("weiluanf_removed-noclear"),
          effect:sub(1, effect:len() - 7)
        )
      end
    )

    local num = 5 - #weiluanEffectList
    local record = { [player] = 0, [to] = 0 }
    weiluanEffectList = table.map(weiluanEffectList, function(effect)
      return effect .. ":::" .. num
    end)

    local choices = room:askToChoices(
      player,
      {
        min_num = 0,
        max_num = #weiluanEffectList,
        choices = weiluanEffectList,
        prompt = "#weiluanf-allocate::" .. to.id,
      }
    )

    for _, effect in ipairs(choices) do
      effect = effect:split(":::")[1]
      room:addPlayerMark(player, "@" .. effect:sub(1, effect:len() - 7) .. "-round-noclear", num)
      record[player] = record[player] + num
    end

    weiluanEffectList = table.filter(weiluanEffectList, function(effect)
      return not table.contains(choices, effect)
    end)
    for _, effect in ipairs(weiluanEffectList) do
      effect = effect:split(":::")[1]
      room:addPlayerMark(to, "@" .. effect:sub(1, effect:len() - 7) .. "-round-noclear", num)
      record[to] = record[to] + num
    end

    if record[player] ~= record[to] then
      for _, p in ipairs({ player, to }) do
        if p:isAlive() then
          room:loseHp(p, 1)
        end
      end
    end
  end,
})

weiluan:addEffect(fk.DrawNCards, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@weiluanf_draw-round-noclear") > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player:getMark("@weiluanf_draw-round-noclear")
  end,
})

weiluan:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("@weiluanf_hand-round-noclear")
  end,
})

weiluan:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card, to)
    if card and card.trueName == "slash" then
      return player:getMark("@weiluanf_slash-round-noclear")
    end
  end,
})

weiluan:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@weiluanf_range-round-noclear")
  end,
})

weiluan:addLoseEffect(function(self, player, isDeath)
  if not isDeath then
    player.room:setPlayerMark(player, "weiluanf_removed-noclear", 0)
  end
end)

return weiluan
