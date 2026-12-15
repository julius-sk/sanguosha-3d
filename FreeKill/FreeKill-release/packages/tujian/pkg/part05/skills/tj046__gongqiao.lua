-- 谋马钧 (tj046__moumajun) / 工巧 (tj046__gongqiao)
-- adapted from tenyear/pkg/tenyear_yj/skills/gongqiao.lua (FreeKill community package, GPL-3.0)

local tj046__gongqiao = fk.CreateSkill {
  name = "tj046__gongqiao",
}

Fk:loadTranslationTable {
  ["tj046__gongqiao"] = "工巧",
  [":tj046__gongqiao"] = "出牌阶段限一次，你可以将一张手牌置于你的任意装备栏（替换原装备）；若你的装备区内有：基本牌，你使用基本牌的数值+1；锦囊牌，你每回合首次使用一种类别的牌后摸一张牌；装备牌，手牌上限+3。",

  ["#tj046__gongqiao"] = "工巧：将一张手牌置入你的装备区",

}

tj046__gongqiao:addEffect("active", {
  anim_type = "support",
  prompt = "#tj046__gongqiao",
  max_phase_use_time = 1,
  card_num = 1,
  target_num = 0,
  can_use = function (self, player)
    return player:usedEffectTimes(tj046__gongqiao.name, Player.HistoryPhase) == 0 and #player:getAvailableEquipSlots() > 0
  end,
  interaction = function(self, player)
    return UI.ComboBox { choices = player:getAvailableEquipSlots() }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local mapper = {
      [Player.WeaponSlot] = "weapon",
      [Player.ArmorSlot] = "armor",
      [Player.OffensiveRideSlot] = "offensive_horse",
      [Player.DefensiveRideSlot] = "defensive_horse",
      [Player.TreasureSlot] = "treasure",
    }
    local card = Fk:cloneCard(mapper[self.interaction.data].."__tj_blank") -- 公共的空白装备（pkg/cards）
    card:addSubcards(effect.cards)
    room:moveCardIntoEquip(player, card, tj046__gongqiao.name, true, player)
  end,
})

tj046__gongqiao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj046__gongqiao.name) and data.card.type == Card.TypeBasic and
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id, true).type == Card.TypeBasic
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
    data.additionalRecover = (data.additionalRecover or 0) + 1
    if data.card.name == "analeptic" and not (data.extra_data and data.extra_data.analepticRecover) then
      data.extra_data = data.extra_data or {}
      data.extra_data.additionalDrank = (data.extra_data.additionalDrank or 0) + 1
    end
  end,
})

tj046__gongqiao:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj046__gongqiao.name) and
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id, true).type == Card.TypeTrick
      end) then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == player and use.card.type == data.card.type
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj046__gongqiao.name)
  end,
})

tj046__gongqiao:addEffect("maxcards", {
  correct_func = function(self, player)
    if
      player:hasSkill(tj046__gongqiao.name) and
      table.find(player:getCardIds("e"), function(id)
        return Fk:getCardById(id, true).type == Card.TypeEquip
      end)
    then
      return 3
    end
  end,
})

-- AI：只往空装备栏里放，放最不值钱的手牌，优先补上装备区还没有的类别（基本/锦囊/装备各有效果）
tj046__gongqiao:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local slot
    for _, s in ipairs(player:getAvailableEquipSlots()) do
      if player:hasEmptyEquipSlot(Util.convertSubtypeAndEquipSlot(s)) then slot = s break end
    end
    if not slot then return nil end
    ai.handler:update("Interaction", "1", "update", slot)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    local have = {}
    for _, id in ipairs(player:getCardIds("e")) do have[Fk:getCardById(id, true).type] = true end
    ai:sortCards(cards, "keep_value")
    local pick = table.find(cards, function(id) return not have[Fk:getCardById(id).type] end) or cards[1]
    return { { pick }, {}, slot }, 50
  end,
})

return tj046__gongqiao
