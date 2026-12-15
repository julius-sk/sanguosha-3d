
local xieer = fk.CreateSkill {
  name = "xieer",
}

Fk:loadTranslationTable{
  ["xieer"] = "挟饵",
  [":xieer"] = "出牌阶段限一次，你可以选择一名其他角色，其选择摸一或两张牌，然后你选择等量项："..
  "1.其下回合开始前，其仅能使用这些牌；2.其下次受到的伤害+1。",

  ["#xieer"] = "挟饵：选择一名其他角色，其摸一或两张牌，你选择等量项",
  ["#xieer-draw"] = "挟饵：摸一或两张牌，%src 选择等量项",
  ["#xieer-choice"] = "挟饵：选择%arg项对 %dest 生效",
  ["xieer_prohibit"] = "下回合开始前，其仅能使用这些牌",
  ["xieer_damage"] = "其下次受到的伤害+1",
  ["@@xieer_prohibit"] = "挟饵 用牌受限",
  ["@xieer_damage"] = "挟饵 受伤+",

  ["$xieer1"] = "",
  ["$xieer2"] = "",
}

xieer:addEffect("active", {
  anim_type = "control",
  prompt = "#xieer",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xieer.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = room:askToNumber(target, {
      min = 1,
      max = 2,
      skill_name = xieer.name,
      prompt = "#xieer-draw:"..player.id,
    })   ---@cast n integer
    local cards = target:drawCards(n, xieer.name)
    if player.dead or target.dead then return end
    local choices = room:askToChoices(player, {
      choices = { "xieer_prohibit", "xieer_damage" },
      min_num = n,
      max_num = n,
      skill_name = xieer.name,
      prompt = "#xieer-choice::"..target.id..":"..n,
      cancelable = false,
    })
    if table.contains(choices, "xieer_prohibit") then
      local mark = target:getTableMark("@@xieer_prohibit")
      table.insertTableIfNeed(mark, cards)
      room:setPlayerMark(target, "@@xieer_prohibit", mark)
    end
    if table.contains(choices, "xieer_damage") then
      room:addPlayerMark(target, "@xieer_damage", 1)
    end
  end,
})

xieer:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@xieer_damage") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@xieer_damage"))
    player.room:setPlayerMark(player, "@xieer_damage", 0)
  end,
})

xieer:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@xieer_prohibit", 0)
  end,
})

xieer:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@@xieer_prohibit") ~= 0 and card then
      if #Card:getIdList(card) == 0 then
        return true
      else
        return table.find(Card:getIdList(card), function (id)
          return not table.contains(player:getTableMark("@@xieer_prohibit"), id)
        end)
      end
    end
  end,
})

return xieer
