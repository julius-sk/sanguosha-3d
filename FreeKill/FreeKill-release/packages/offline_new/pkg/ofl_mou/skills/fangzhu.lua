local fangzhu = fk.CreateSkill({
  name = "ofl_mou__fangzhu",
})

Fk:loadTranslationTable{
  ["ofl_mou__fangzhu"] = "放逐",
  [":ofl_mou__fangzhu"] = "出牌阶段限一次，你可以选择一名其他角色，移去任意数量的“颂”标记令其执行一次“流放”：<br>"..
  "2枚，只能使用基本牌直到其下个回合结束；<br>"..
  "4枚，不可响应除其外的角色使用的牌直到其下个回合结束；<br>" ..
  "6枚，只能使用锦囊牌直到其下个回合结束；<br>"..
  "6枚，武将技能失效直到其下个回合结束；<br>"..
  "8枚，只能使用装备牌直到其下个回合结束；<br>"..
  "8枚，翻面。",

  ["#ofl_mou__fangzhu"] = "放逐：选择一名角色，消耗对应的“颂”标记对其进行限制",
  ["#ofl_mou__fangzhu_prohibit"] = "放逐",
  ["@ofl_mou__fangzhu_limit"] = "放逐限",
  ["@@ofl_mou__fangzhu_skill_nullified"] = "放逐 技能失效",
  ["@@ofl_mou__fangzhu_disresponsable"] = "放逐 不可响应",
  ["ofl_mou__fangzhu_only_basic"] = "2枚：只可使用基本牌",
  ["ofl_mou__fangzhu_disresponsable"] = "4枚：不可响应他人牌",
  ["ofl_mou__fangzhu_only_trick"] = "6枚：只可使用锦囊牌",
  ["ofl_mou__fangzhu_nullify_skill"] = "6枚：武将技能失效",
  ["ofl_mou__fangzhu_only_equip"] = "8枚：只可使用装备牌",
  ["ofl_mou__fangzhu_turn_over"] = "8枚：翻面",

  ["$ofl_mou__fangzhu1"] = "朕于天下无所不容，而况汝乎？",
  ["$ofl_mou__fangzhu2"] = "世子之争素来如此，朕予改封已是仁慈！",
}

fangzhu:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_mou__fangzhu",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local all_choices = {
      "ofl_mou__fangzhu_only_basic",
      "ofl_mou__fangzhu_disresponsable",
      "ofl_mou__fangzhu_only_trick",
      "ofl_mou__fangzhu_nullify_skill",
      "ofl_mou__fangzhu_only_equip",
      "ofl_mou__fangzhu_turn_over",
    }
    local choices = {}
    local n = player:getMark("@ofl_mou__xingshang_song")
    if n > 1 then
      table.insert(choices, all_choices[1])
      if n > 3 then
        table.insert(choices, all_choices[2])
        if n > 5 then
          table.insert(choices, all_choices[3])
          table.insert(choices, all_choices[4])
          if n > 7 then
            table.insert(choices, all_choices[5])
            table.insert(choices, all_choices[6])
          end
        end
      end
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
      player:getMark("@ofl_mou__xingshang_song") > 1
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]

    local choice = self.interaction.data
    if choice:startsWith("ofl_mou__fangzhu_only") then
      choice = choice:sub(-5)
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", choice == "basic" and 2 or (choice == "trick" and 6 or 8))
      local limit_mark = target:getTableMark("@ofl_mou__fangzhu_limit")
      table.insertIfNeed(limit_mark, choice.."_char")
      room:setPlayerMark(target, "@ofl_mou__fangzhu_limit", limit_mark)
    elseif choice == "ofl_mou__fangzhu_disresponsable" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 4)
      room:setPlayerMark(target, "@@ofl_mou__fangzhu_disresponsable", 1)
    elseif choice == "ofl_mou__fangzhu_nullify_skill" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 6)
      room:setPlayerMark(target, "@@ofl_mou__fangzhu_skill_nullified", 1)
    elseif choice == "ofl_mou__fangzhu_turn_over" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 8)
      target:turnOver()
    end
  end,
})

fangzhu:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    for _, name in ipairs({ "@ofl_mou__fangzhu_limit", "@@ofl_mou__fangzhu_skill_nullified", "@@ofl_mou__fangzhu_disresponsable" }) do
      player.room:setPlayerMark(player, name, 0)
    end
  end,
})

fangzhu:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.find(player.room.alive_players, function(p)
      return p:getMark("@@ofl_mou__fangzhu_disresponsable") > 0 and p ~= target
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@@ofl_mou__fangzhu_disresponsable") > 0 and p ~= target then
        data:setDisresponsive(p)
      end
    end
  end,
})

fangzhu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card then
      local limitedTypes = player:getTableMark("@ofl_mou__fangzhu_limit")
      if #limitedTypes > 0 then
        return table.every(limitedTypes, function (type) return type ~= card:getTypeString() .. "_char" end)
      end
    end
  end,
})

fangzhu:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    return from:getMark("@@ofl_mou__fangzhu_skill_nullified") > 0 and skill:isPlayerSkill(from)
  end
})

return fangzhu
