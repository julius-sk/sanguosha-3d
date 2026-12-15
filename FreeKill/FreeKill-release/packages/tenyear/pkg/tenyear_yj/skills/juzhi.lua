
local juzhi = fk.CreateSkill{
  name = "juzhi",
  max_branches_use_time = {
    ["spade"] = {
      [Player.HistoryPhase] = 1
    },
    ["heart"] = {
      [Player.HistoryPhase] = 1
    },
    ["club"] = {
      [Player.HistoryPhase] = 1
    },
    ["diamond"] = {
      [Player.HistoryPhase] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["juzhi"] = "踞峙",
  [":juzhi"] = "出牌阶段每种花色限一次，你可以将一张手牌置于你的空置装备栏，视为对攻击范围内的一名角色使用一张【杀】；"..
  "回合结束时，若你在以此法指定的目标攻击范围内，其可以弃置一张牌并视为对你使用一张【杀】。",

  ["#juzhi"] = "踞峙：将一张牌置于你的空置装备栏，然后视为使用一张无次数限制的【杀】",
  ["#juzhi-slash"] = "踞峙：视为使用一张【杀】",
  ["#juzhi-ask"] = "踞峙：你可以弃置一张牌，视为对 %src 使用【杀】",

  ["$juzhi1"] = "嗨嘿！此山是我开！此城是我栽！",
  ["$juzhi2"] = "要打这城下过，哼！管杀不管埋！",
}

juzhi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#juzhi",
  card_num = 1,
  target_num = 0,
  interaction = function (self, player)
    local choices = {}
    for _, slot in ipairs({
      Player.WeaponSlot,
      Player.ArmorSlot,
      Player.OffensiveRideSlot,
      Player.DefensiveRideSlot,
      Player.TreasureSlot,
    }) do
      if player:hasEmptyEquipSlot(Util.convertSubtypeAndEquipSlot(slot)) then
        table.insert(choices, slot)
      end
    end
    return UI.ComboBox { choices = choices }
  end,
  can_use = function(self, player)
    return player:hasEmptyEquipSlot()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and
      juzhi:withinBranchTimesLimit(player, Fk:getCardById(to_select):getSuitString(), Player.HistoryPhase)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:addSkillBranchUseHistory(juzhi.name, Fk:getCardById(effect.cards[1]):getSuitString(), Player.HistoryPhase)
    local mapper = {
      [Player.WeaponSlot] = "weapon",
      [Player.ArmorSlot] = "armor",
      [Player.OffensiveRideSlot] = "offensive_horse",
      [Player.DefensiveRideSlot] = "defensive_horse",
      [Player.TreasureSlot] = "treasure",
    }
    local card = Fk:cloneCard(mapper[self.interaction.data].."__juzhi", nil, nil, juzhi.name, effect.cards)
    room:moveCardIntoEquip(player, card, juzhi.name, false, player)
    if player.dead then return end
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = juzhi.name,
      prompt = "#juzhi-slash",
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      cancelable = false,
    })
    if use and not player.dead then
      local mark = player:getTableMark("juzhi-turn")
      table.insertTableIfNeed(mark, use.tos)
      room:setPlayerMark(player, "juzhi-turn", mark)
    end
  end,
})

juzhi:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(juzhi.name) and
      table.find(player:getTableMark("juzhi-turn"), function (p)
        return p:inMyAttackRange(player) and not p:isNude()
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = player:getTableMark("juzhi-turn")
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if p:inMyAttackRange(player) and not p:isNude() and
        #room:askToDiscard(p, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = juzhi.name,
          prompt = "#juzhi-ask:"..player.id,
          cancelable = true,
        }) > 0 then
        if not player.dead then
          room:useVirtualCard("slash", nil, p, player, juzhi.name, true)
        end
      end
    end
  end,
})

return juzhi
