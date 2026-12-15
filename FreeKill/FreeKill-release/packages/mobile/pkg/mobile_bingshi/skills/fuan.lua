
local fuan = fk.CreateSkill{
  name = "fuan",
}

Fk:loadTranslationTable{
  ["fuan"] = "伏暗",
  [":fuan"] = "结束阶段，你可以将基础和因〖引弦〗获得的攻击范围调整至0，摸X张牌（X为本次减少的攻击范围，且至多为5），"..
  "并记录一个手牌中的花色（每轮每花色限一次）。"..
  "其他角色的回合结束时，你可以清除一个本回合进入过弃牌堆的花色，视为对一名角色使用一张无距离限制的【杀】，"..
  "若造成伤害，你可以选择一项：1.发动〖伏暗〗（不可记录本次清除的花色）；2.其下回合结束前，其技能失效。",

  ["#fuan-invoke"] = "伏暗：你可以将攻击范围减至0，摸等量的牌，然后记录一个花色",
  ["#fuan-suit"] = "伏暗：记录一个手牌中的花色",
  ["@[suits]fuan"] = "伏暗",
  ["#fuan-slash"] = "伏暗：你可以清除记录，视为使用一张无距离限制的【杀】",
  ["#fuan-choice"] = "伏暗：请选择一项",
  ["fuan_invoke"] = "发动“伏暗”",
  ["fuan_invalidity"] = "令%dest技能失效",
  ["@@fuan"] = "伏暗 技能失效",

  ["$fuan1"] = "",
  ["$fuan2"] = "",
}

local U = require "packages.utility.utility"

fuan:addAuxActiveSkill("#fuan_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    return UI.OptionBox { options = self.suits, direct_send = true }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    return #selected == 0 and to_select ~= player and
      not player:isProhibited(to_select, Fk:cloneCard("slash", nil, nil, fuan.name))
  end,
})

fuan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuan.name) and player.phase == Player.Finish
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fuan.name,
      prompt = "#fuan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n1 = player:getMark("yinxian")
    room:setPlayerMark(player, "yinxian", 0)
    local n2 = player:getAttackRange(player:getCardIds("e"))
    --似乎不会把基础1攻击范围减至0，但仍能产生1摸牌
    if n2 > 1 then
      room:addPlayerMark(player, fuan.name, n2 - 1)
    end
    room:setPlayerMark(player, "@yinxian", player:getAttackRange())
    if n1 + n2 > 0 then
      player:drawCards(math.min(n1 + n2, 5), fuan.name)
      if player:isKongcheng() then return end
    end
    local suits = {}
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card.suit ~= Card.NoSuit and not table.contains(player:getTableMark("fuan-round"), card.suit) then
        table.insertIfNeed(suits, card:getSuitString(true))
      end
    end
    if #suits > 0 then
      local suit = room:askToChoice(player, {
        choices = suits,
        skill_name = fuan.name,
        prompt = "#fuan-suit",
      })
      suit = U.ConvertSuit(suit, "sym", "int")
      room:addTableMark(player, "@[suits]fuan", suit)
      room:addTableMark(player, "fuan-round", suit)
    end
  end,
})

fuan:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(fuan.name) and target ~= player and
      player:getMark("@[suits]fuan") ~= 0 and
      player:canUse(Fk:cloneCard("slash", nil, nil, fuan.name), { bypass_distances = true, bypass_times = true }) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(player:getTableMark("@[suits]fuan"), info.beforeCard.suit) then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local suits = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getTableMark("@[suits]fuan"), info.beforeCard.suit) then
              table.insertIfNeed(suits, info.beforeCard:getSuitString(true))
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#fuan_active",
      prompt = "#fuan-slash",
      extra_data = {
        suits = suits,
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
    local suit = event:getCostData(self).choice
    room:removeTableMark(player, "@[suits]fuan", U.ConvertSuit(suit, "sym", "int"))
    local use = room:useVirtualCard("slash", nil, player, to, fuan.name, true)
    if use and use.damageDealt and not player.dead then
      local choices = { "fuan_invoke" }
      if not to.dead then
        table.insert(choices, "fuan_invalidity::"..to.id)
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = fuan.name,
        prompt = "#fuan-choice",
        cancelable = true,
      })
      if choice == "Cancel" then return end
      if choice == "fuan_invoke" then
        local n1 = player:getMark("yinxian")
        room:setPlayerMark(player, "yinxian", 0)
        local n2 = player:getAttackRange(player:getCardIds("e"))
        if n2 > 0 then
          room:addPlayerMark(player, fuan.name, n2)
        end
        room:setPlayerMark(player, "@yinxian", player:getAttackRange())
        if n1 + n2 > 0 then
          player:drawCards(math.min(n1 + n2, 5), fuan.name)
          if player:isKongcheng() then return end
        end
        local suits = {}
        for _, id in ipairs(player:getCardIds("h")) do
          local card = Fk:getCardById(id)
          if card.suit ~= Card.NoSuit and not table.contains(player:getTableMark("fuan-round"), card.suit) then
            table.insertIfNeed(suits, card:getSuitString(true))
          end
        end
        table.removeOne(suits, suit)
        if #suits > 0 then
          suit = room:askToChoice(player, {
            choices = suits,
            skill_name = fuan.name,
            prompt = "#fuan-suit",
          })
          suit = U.ConvertSuit(suit, "sym", "int")
          room:addTableMark(player, "@[suits]fuan", suit)
          room:addTableMark(player, "fuan-round", suit)
        end
      else
        room:setPlayerMark(to, "@@fuan", 1)
      end
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@fuan", 0)
  end,
})

fuan:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return -from:getMark(fuan.name)
  end,
})

fuan:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    if from:getMark("@@fuan") > 0 then
      return skill:isPlayerSkill(from)
    end
  end,
})

fuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@[suits]fuan", 0)
end)

local AI = Fk.Ltk.AI
fuan:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return fuan
