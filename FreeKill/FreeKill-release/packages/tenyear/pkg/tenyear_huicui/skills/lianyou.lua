local lianyou = fk.CreateSkill {
  name = "lianyou",
  max_branches_use_time = {
    ["lianyou_recover"] = {
      [Player.HistoryRound] = 1,
    },
    ["lianyou_equip"] = {
      [Player.HistoryRound] = 1,
    },
    ["lianyou_draw"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["lianyou"] = "怜幼",
  [":lianyou"] = "每轮每项限一次，你的回合开始或你受到伤害后，你可以选择一项："..
  "1.令一名角色回复1点体力；2.令一名角色随机使用牌堆或弃牌堆中两张装备牌；3.摸三张牌并可以交给一名其他角色三张牌。",

  ["#lianyou-invoke"] = "怜幼：你可以选择一项执行",
  ["lianyou_recover"] = "令一名角色回复1点体力",
  ["lianyou_equip"] = "令一名角色随机使用两张装备",
  ["lianyou_draw"] = "摸三张牌并可以交出三张牌",
  ["#lianyou-use"] = "怜幼：你可以%arg",
  ["#lianyou-give"] = "怜幼：你可以交给一名其他角色三张牌",

  ["$lianyou1"] = "莫惊，莫啼，阿娘守着你~",
  ["$lianyou2"] = "我儿入怀，方觉天下皆安。",
}

lianyou:addAuxActiveSkill("#lianyou_active", {
  prompt = function(self, player, selected_cards, selected_targets)
    if self.interaction.data then
      return "#lianyou-use:::" .. self.interaction.data
    end
    return "#lianyou-invoke"
  end,
  interaction_helper = function(self, player)
    local choices, all_choices = {}, {}
    for _, choice in ipairs({ "lianyou_recover", "lianyou_equip", "lianyou_draw" }) do
      table.insert(all_choices, choice)
      if lianyou:withinBranchTimesLimit(player, choice, Player.HistoryRound) then
        table.insert(choices, choice)
      end
    end
    return UI.OptionBox { options = choices, all_options = all_choices }
  end,
  card_num = 0,
  target_num = function(self)
    return table.contains({ "lianyou_recover", "lianyou_equip" }, self.interaction.data) and 1 or 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      if self.interaction.data == "lianyou_recover" then
        return to_select:isWounded()
      elseif self.interaction.data == "lianyou_equip" then
        return true
      elseif self.interaction.data == "lianyou_draw" then
        return false
      end
    end
  end,
})

---@type TrigSkelSpec<TurnFunc>
local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianyou.name) and
      player:usedSkillTimes(lianyou.name, Player.HistoryRound) < 3
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#lianyou_active",
      cancelable = true,
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    player:addSkillBranchUseHistory(lianyou.name, choice, 1)
    if choice == "lianyou_recover" then
      local to = event:getCostData(self).tos[1]
      room:recover({
        who = to,
        num = 1,
        recoverBy = player,
        skillName = lianyou.name,
      })
    elseif choice == "lianyou_equip" then
      local to = event:getCostData(self).tos[1]
      local all_subtypes = {
        Card.SubtypeWeapon,
        Card.SubtypeArmor,
        Card.SubtypeDefensiveRide,
        Card.SubtypeOffensiveRide,
        Card.SubtypeTreasure,
      }
      for _ = 1, 2 do
        local subtypes = table.filter(all_subtypes, function(cardSubtype)
          return to:hasEmptyEquipSlot(cardSubtype)
        end)
        if #subtypes == 0 then break end
        local cards = table.filter(room.draw_pile, function(id)
          local card = Fk:getCardById(id)
          return card.type == Card.TypeEquip and table.contains(subtypes, card.sub_type) and to:canUseTo(card, to)
        end)
        for _, id in ipairs(room.discard_pile) do
          local card = Fk:getCardById(id)
          if card.type == Card.TypeEquip and table.contains(subtypes, card.sub_type) and to:canUseTo(card, to) then
            table.insert(cards, id)
          end
        end
        if #cards == 0 then break end
        room:useCard{
          from = to,
          tos = { to },
          card = Fk:getCardById(room:tableRandomPick(cards)),
        }
      end
    elseif choice == "lianyou_draw" then
      player:drawCards(3, lianyou.name)
      if #player:getCardIds("he") < 3 or #room:getOtherPlayers(player, false) == 0 then return end
      local to, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 3,
        max_card_num = 3,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = lianyou.name,
        prompt = "#lianyou-give",
        cancelable = true,
      })
      if #to > 0 and #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, to[1], fk.ReasonGive, lianyou.name, nil, false, player)
      end
    end
  end,
}

lianyou:addEffect(fk.TurnStart, spec)
lianyou:addEffect(fk.Damaged, spec)

return lianyou
