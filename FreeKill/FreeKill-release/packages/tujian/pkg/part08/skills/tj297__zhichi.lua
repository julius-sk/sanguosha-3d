-- General: 谋陈宫 (tj297__mouchengong)
-- Skill: 智迟 (tj297__zhichi)
-- adapted from yj/pkg/yj2011/skills/zhichi.lua (option 1), the rest is original

local zhichi = fk.CreateSkill {
  name = "tj297__zhichi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj297__zhichi"] = "智迟",
  [":tj297__zhichi"] = "锁定技，当你于回合外受到1点伤害后，你选择一项： 1. 本回合【杀】和普通锦囊牌对你无效；2.本回合结束时你发动一次“明策”；3.你的回合开始时你视为使用一张本轮使用过的普通锦囊牌。",

  ["#tj297__zhichi-choice"] = "智迟：请选择一项",
  ["tj297__zhichi_nullify"] = "本回合【杀】和普通锦囊牌对你无效",
  ["tj297__zhichi_mingce"] = "本回合结束时你发动一次“明策”",
  ["tj297__zhichi_trick"] = "你的回合开始时视为使用一张本轮使用过的普通锦囊牌",
  ["#tj297__zhichi-mingce"] = "智迟：你可以发动一次“明策”",
  ["#tj297__zhichi-use"] = "智迟：视为使用一张本轮使用过的普通锦囊牌",
  ["@@tj297__zhichi-turn"] = "智迟",
  ["@tj297__zhichi_trick"] = "智迟",
}

zhichi:addEffect(fk.Damaged, {
  anim_type = "defensive",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhichi.name) and player.room.current ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "tj297__zhichi_nullify", "tj297__zhichi_mingce", "tj297__zhichi_trick" }
    local choices = table.simpleClone(all_choices)
    if player:getMark("@@tj297__zhichi-turn") > 0 then
      table.removeOne(choices, "tj297__zhichi_nullify")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = zhichi.name,
      prompt = "#tj297__zhichi-choice",
    })
    if choice == "tj297__zhichi_nullify" then
      room:setPlayerMark(player, "@@tj297__zhichi-turn", 1)
    elseif choice == "tj297__zhichi_mingce" then
      room:addPlayerMark(player, "tj297__zhichi_mingce-turn", 1)
    else
      room:addPlayerMark(player, "@tj297__zhichi_trick", 1)
    end
  end,
})

-- option 1
zhichi:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:getMark("@@tj297__zhichi-turn") > 0 and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_use = function (self, event, target, player, data)
    data:setNullified(player)
  end,
})

-- option 2
zhichi:addEffect(fk.TurnEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and player:getMark("tj297__zhichi_mingce-turn") > 0 and
      player:hasSkill("tj297__mingce", true)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = player:getMark("tj297__zhichi_mingce-turn")
    room:setPlayerMark(player, "tj297__zhichi_mingce-turn", 0)
    for _ = 1, n do
      if player.dead or player:isNude() then break end
      local success = room:askToUseActiveSkill(player, {
        skill_name = "tj297__mingce",
        prompt = "#tj297__zhichi-mingce",
        cancelable = true,
      })
      if not success then break end
    end
  end,
})

-- option 3
zhichi:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and player:getMark("@tj297__zhichi_trick") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@tj297__zhichi_trick")
    room:setPlayerMark(player, "@tj297__zhichi_trick", 0)
    for _ = 1, n do
      if player.dead then break end
      local names = {}
      room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
        local use = e.data
        if use.card:isCommonTrick() then
          table.insertIfNeed(names, use.card.name)
        end
      end, Player.HistoryRound)
      if #names == 0 then break end
      room:askToUseVirtualCard(player, {
        name = names,
        skill_name = zhichi.name,
        prompt = "#tj297__zhichi-use",
        cancelable = false,
      })
    end
  end,
})

return zhichi
