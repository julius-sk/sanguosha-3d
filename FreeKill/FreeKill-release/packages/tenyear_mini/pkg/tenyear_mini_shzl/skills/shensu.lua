
local shensu = fk.CreateSkill {
  name = "ty_m__shensu"
}

Fk:loadTranslationTable{
  ["ty_m__shensu"] = "神速",
  [":ty_m__shensu"] = "你可以选择至多三项：1.跳过判定阶段和摸牌阶段；2.跳过出牌阶段并弃置一张非基本牌；3.跳过弃牌阶段并翻面。"..
  "你每选择一项，视为使用一张无距离限制的【杀】并摸一张牌。",

  ["#ty_m__shensu1-choose"] = "神速：跳过判定阶段和摸牌阶段，摸一张牌，视为使用一张无距离限制的【杀】",
  ["#ty_m__shensu2-choose"] = "神速：跳过出牌阶段，弃置一张非基本牌并摸一张牌，视为使用一张无距离限制的【杀】",
  ["#ty_m__shensu3-choose"] = "神速：跳过弃牌阶段，翻面并摸一张牌，视为使用一张无距离限制的【杀】",

  ["$ty_m__shensu1"] = "",
  ["$ty_m__shensu2"] = "",
}

shensu:addEffect(fk.EventPhaseChanging, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shensu.name) and not data.skipped then
      if data.phase == Player.Judge then
        if not player:canSkip(Player.Draw) then return end
      elseif data.phase == Player.Play then
        if player:isNude() then return end
      end
      return table.find(player.room:getOtherPlayers(player, false), function (p)
        return player:canUseTo(Fk:cloneCard("slash"), p, { bypass_distances = true, bypass_times = true })
      end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local slash = Fk:cloneCard("slash")
    local max_num = slash.skill:getMaxTargetNum(player, slash)
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canUseTo(slash, p, { bypass_distances = true, bypass_times = true })
    end)
    if data.phase == Player.Judge or data.phase == Player.Discard then
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = max_num,
        targets = targets,
        skill_name = shensu.name,
        prompt = "#ty_m__shensu"..(data.phase == Player.Judge and 1 or 3).."-choose",
        cancelable = true,
      })
      if #tos > 0 then
        event:setCostData(self, { tos = tos })
        return true
      end
    elseif data.phase == Player.Play then
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1,
        max_card_num = 1,
        min_num = 1,
        max_num = max_num,
        targets = targets,
        pattern = ".|.|.|.|.|^basic",
        skill_name = shensu.name,
        prompt = "#ty_m__shensu2-choose",
        cancelable = true,
        will_throw = true,
      })
      if #tos > 0 and #cards > 0 then
        event:setCostData(self, {tos = tos, cards = cards})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    if data.phase == Player.Judge then
      player:skip(Player.Draw)
    elseif data.phase == Player.Play then
      room:throwCard(event:getCostData(self).cards, shensu.name, player, player)
    elseif data.phase == Player.Discard then
      player:turnOver()
    end
    if player.dead then return end
    player:drawCards(1, shensu.name)
    if player.dead then return end
    local targets = event:getCostData(self).tos or {}
    room:sortByAction(targets)
    room:useVirtualCard("slash", nil, player, targets, shensu.name, true)
  end,
})

return shensu
