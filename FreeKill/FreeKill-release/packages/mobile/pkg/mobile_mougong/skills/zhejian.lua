
local zhejian = fk.CreateSkill{
  name = "zhejian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["zhejian"] = "谪奸",
  [":zhejian"] = "限定技，出牌阶段，你可以弃置所有基本牌并选择一名角色。"..
  "然后直至其因此进入濒死前，每回合首次有角色连续使用牌指定其为目标后，使用者选择一项：1.对其造成1点伤害；2.令一号位角色摸两张牌。",

  ["#zhejian"] = "谪奸：弃置所有基本牌并指定一名角色，其被连续使用牌后，使用者选择对其造成伤害或令一号位摸牌",
  ["zhejian_damage"] = "对 %dest 造成1点伤害",
  ["zhejian_draw"] = "%dest 摸两张牌",
  ["@@zhejian"] = "谪奸",

  ["$zhejian1"] = "",
  ["$zhejian2"] = "",
}

zhejian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#zhejian",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhejian.name, Player.HistoryGame) == 0 and
      table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).type == Card.TypeBasic and not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id).type == Card.TypeBasic and not player:prohibitDiscard(id)
    end)
    room:throwCard(cards, zhejian.name, player, player)
    if target.dead then return end
    room:addTableMarkIfNeed(target, "@@zhejian", player)
  end,
})

zhejian:addEffect(fk.TargetSpecified, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if table.contains(data.to:getTableMark("@@zhejian"), player) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and target then
      local use_events = player.room.logic:getEventsByRule(GameEvent.UseCard, 2, function (e)
        return e.data.from == target
      end, nil, Player.HistoryTurn)
      return #use_events == 2 and
        table.every(use_events, function (e)
          return table.contains(e.data.tos, data.to)
        end)
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(zhejian.name)
    room:notifySkillInvoked(player, self.name, "offensive")
    if target.dead then return end
    local choices = { "zhejian_damage::"..data.to.id }
    local lord = room:getPlayerBySeat(1)
    if not lord.dead then
      table.insert(choices, "zhejian_draw::"..lord.id)
    end
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = zhejian.name,
    })
    if choice:startsWith("zhejian_damage") then
      room:damage{
        from = target,
        to = data.to,
        damage = 1,
        skillName = zhejian.name,
      }
    else
      lord:drawCards(2, zhejian.name)
    end
  end,
})

zhejian:addEffect(fk.EnterDying, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.damage and data.damage.skillName == zhejian.name
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@zhejian", 0)
  end,
})

return zhejian
