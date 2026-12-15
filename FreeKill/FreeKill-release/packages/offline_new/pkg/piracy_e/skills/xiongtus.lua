
local xiongtus = fk.CreateSkill {
  name = "ofl_shi__xiongtus",
  max_branches_use_time = {
    ["prey"] = {
      [Player.HistoryPhase] = 1
    },
    ["discard"] = {
      [Player.HistoryPhase] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["ofl_shi__xiongtus"] = "凶图",
  [":ofl_shi__xiongtus"] = "出牌阶段每项各限一次，你可以展示一名其他角色的一张手牌，然后选择一项：" ..
  "1.获得此牌，本回合内你使用与此牌颜色相同的牌时，可以摸一张牌；2.弃置X张牌，对其造成1点伤害（X为本回合未因此展示过的花色数）。",

  ["#ofl_shi__xiongtus"] = "凶图：展示一名角色一张手牌，你选择获得此牌，或弃牌并对其造成伤害",
  ["ofl_shi__xiongtus_prey"] = "获得此牌，本回合使用同色牌时摸一张牌",
  ["ofl_shi__xiongtus_discard"] = "弃置%arg张牌对 %dest 造成1点伤害",
  ["@[suits]ofl_shi__xiongtus-turn"] = "凶图",
  ["@@ofl_shi__xiongtus-inhand"] = "凶图",
  ["#ofl_shi__xiongtus-discard"] = "凶图：弃置%arg张牌对 %dest 造成1点伤害",
  ["#ofl_shi__xiongtus-draw"] = "凶图：你可以摸一张牌",

  ["$ofl_shi__xiongtus1"] = "明日置酒设宴，还望使君勿辞。",
  ["$ofl_shi__xiongtus2"] = "使君病未善平，有常服药酒，可取之。",
  ["$ofl_shi__xiongtus3"] = "诸葛恪跋扈自恣，峻请为陛下除之。",
  ["$ofl_shi__xiongtus4"] = "诸葛恪民心尽失，此实为大好之机。",
}

xiongtus:addEffect("active", {
  audio_index = { 1, 2 },
  anim_type = "offensive",
  prompt = "#ofl_shi__xiongtus",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = xiongtus.name,
    })
    local suit, color = Fk:getCardById(card).suit, Fk:getCardById(card).color
    target:showCards(card)
    room:addTableMarkIfNeed(player, "@[suits]ofl_shi__xiongtus-turn", suit)
    if player.dead or target.dead then return end
    local n = 4 - #player:getTableMark("@[suits]ofl_shi__xiongtus-turn")
    local all_choices = {
      "ofl_shi__xiongtus_prey",
      "ofl_shi__xiongtus_discard::"..target.id..":"..n,
    }
    local choices = table.simpleClone(all_choices)
    if not xiongtus:withinBranchTimesLimit(player, "discard", Player.HistoryPhase) then
      table.remove(choices, 2)
    end
    if not xiongtus:withinBranchTimesLimit(player, "prey", Player.HistoryPhase) then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = xiongtus.name,
      all_choices = all_choices,
    })
    if choice == "ofl_shi__xiongtus_prey" then
      player:addSkillBranchUseHistory(xiongtus.name, "prey", 1)
      if table.contains(target:getCardIds("h"), card) then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, xiongtus.name, nil, true, player, "@@ofl_shi__xiongtus-inhand")
        if player.dead then return end
      end
      room:addTableMarkIfNeed(player, "ofl_shi__xiongtus_draw-turn", color)
    else
      local cards = table.filter(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end)
      if #cards >= n then
        player:addSkillBranchUseHistory(xiongtus.name, "discard", 1)
        if n > 0 then
          room:askToDiscard(player, {
            min_num = n,
            max_num = n,
            include_equip = true,
            skill_name = xiongtus.name,
            prompt = "#ofl_shi__xiongtus-discard::"..target.id..":"..n,
            cancelable = false,
          })
        end
        if not target.dead then
          room:damage{
            from = player,
            to = target,
            damage = 1,
            skill_name = xiongtus.name,
          }
        end
      end
    end
  end,
}, { check_skill_limit = true })

xiongtus:addEffect(fk.CardUsing, {
  audio_index = { 3, 4 },
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      table.contains(player:getTableMark("ofl_shi__xiongtus_draw-turn"), data.card.color)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiongtus.name,
      prompt = "#ofl_shi__xiongtus-draw",
    })
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, xiongtus.name)
  end,
})

return xiongtus
