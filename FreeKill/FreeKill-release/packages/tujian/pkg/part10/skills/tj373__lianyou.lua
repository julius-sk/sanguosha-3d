-- General: 环淑君 (tj373__huanshujun) / Skill: 怜幼 (tj373__lianyou)
-- adapted from tenyear/pkg/tenyear_huicui/skills/lianyou.lua (GPL-3.0)
local tj373__lianyou = fk.CreateSkill {
  name = "tj373__lianyou",
  max_branches_use_time = {
    ["tj373__lianyou_recover"] = {
      [Player.HistoryRound] = 1,
    },
    ["tj373__lianyou_equip"] = {
      [Player.HistoryRound] = 1,
    },
    ["tj373__lianyou_draw"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["tj373__lianyou"] = "怜幼",
  [":tj373__lianyou"] = "每轮每项限一次，回合开始时或当你受到伤害后，你可以选择一项：1.令一名角色回复1点体力；2.令一名角色随机使用牌堆或弃牌堆中两张装备牌；3.摸三张牌并可以交给一名其他角色三张牌。",

  ["#tj373__lianyou-invoke"] = "怜幼：你可以选择一项执行",
  ["tj373__lianyou_recover"] = "令一名角色回复1点体力",
  ["tj373__lianyou_equip"] = "令一名角色随机使用两张装备",
  ["tj373__lianyou_draw"] = "摸三张牌并可以交出三张牌",
  ["#tj373__lianyou-use"] = "怜幼：你可以%arg",
  ["#tj373__lianyou-give"] = "怜幼：你可以交给一名其他角色三张牌",

}

tj373__lianyou:addAuxActiveSkill("#tj373__lianyou_active", {
  prompt = function(self, player, selected_cards, selected_targets)
    if self.interaction.data then
      return "#tj373__lianyou-use:::" .. self.interaction.data
    end
    return "#tj373__lianyou-invoke"
  end,
  interaction_helper = function(self, player)
    local choices, all_choices = {}, {}
    for _, choice in ipairs({ "tj373__lianyou_recover", "tj373__lianyou_equip", "tj373__lianyou_draw" }) do
      table.insert(all_choices, choice)
      if tj373__lianyou:withinBranchTimesLimit(player, choice, Player.HistoryRound) then
        table.insert(choices, choice)
      end
    end
    return UI.OptionBox { options = choices, all_options = all_choices }
  end,
  card_num = 0,
  target_num = function(self)
    return table.contains({ "tj373__lianyou_recover", "tj373__lianyou_equip" }, self.interaction.data) and 1 or 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      if self.interaction.data == "tj373__lianyou_recover" then
        return to_select:isWounded()
      elseif self.interaction.data == "tj373__lianyou_equip" then
        return true
      elseif self.interaction.data == "tj373__lianyou_draw" then
        return false
      end
    end
  end,
})

---@type TrigSkelSpec<TurnFunc>
local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj373__lianyou.name) and
      player:usedSkillTimes(tj373__lianyou.name, Player.HistoryRound) < 3
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj373__lianyou_active",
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
    player:addSkillBranchUseHistory(tj373__lianyou.name, choice, 1)
    if choice == "tj373__lianyou_recover" then
      local to = event:getCostData(self).tos[1]
      room:recover({
        who = to,
        num = 1,
        recoverBy = player,
        skillName = tj373__lianyou.name,
      })
    elseif choice == "tj373__lianyou_equip" then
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
    elseif choice == "tj373__lianyou_draw" then
      player:drawCards(3, tj373__lianyou.name)
      if #player:getCardIds("he") < 3 or #room:getOtherPlayers(player, false) == 0 then return end
      local to, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 3,
        max_card_num = 3,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = tj373__lianyou.name,
        prompt = "#tj373__lianyou-give",
        cancelable = true,
      })
      if #to > 0 and #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, to[1], fk.ReasonGive, tj373__lianyou.name, nil, false, player)
      end
    end
  end,
}

tj373__lianyou:addEffect(fk.TurnStart, spec)
tj373__lianyou:addEffect(fk.Damaged, spec)

-- AI：三项里挑收益最高的一项（回血给最需要的友方 / 装备给空栏最多的友方 / 自己摸三张）。
-- 摸牌后交牌：只在自己手牌超出手牌上限时，把最不值钱的三张交给手牌最少的友方。
local EQUIP_SUBTYPES = { Card.SubtypeWeapon, Card.SubtypeArmor, Card.SubtypeDefensiveRide,
  Card.SubtypeOffensiveRide, Card.SubtypeTreasure }

local function lianyouBest(ai)
  local player = ai.player
  local best, best_val = nil, 0
  local function try(choice, tos, v)
    if v > best_val then best, best_val = { {}, tos, choice }, v end
  end
  for _, choice in ipairs({ "tj373__lianyou_recover", "tj373__lianyou_equip", "tj373__lianyou_draw" }) do
    if tj373__lianyou:withinBranchTimesLimit(player, choice, Player.HistoryRound) then
      if choice == "tj373__lianyou_draw" then
        try(choice, {}, ai:getBenefitOfEvents(function(logic)
          logic:drawCards(player, 3, tj373__lianyou.name)
        end))
      else
        for _, p in ipairs(ai.room.alive_players) do
          if ai:isFriend(p) then
            if choice == "tj373__lianyou_recover" and p:isWounded() then
              try(choice, { p }, ai:getBenefitOfEvents(function(logic)
                logic:recover { who = p, num = 1, recoverBy = player, skillName = tj373__lianyou.name }
              end))
            elseif choice == "tj373__lianyou_equip" then
              local empty = #table.filter(EQUIP_SUBTYPES, function(t) return p:hasEmptyEquipSlot(t) end)
              try(choice, { p }, 60 * math.min(2, empty))
            end
          end
        end
      end
    end
  end
  return best, best_val
end

tj373__lianyou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "#tj373__lianyou_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    return lianyouBest(ai)
  end,
})

local function lianyouGive(ai)
  if ai.mem.tj373__lianyou ~= nil then return ai.mem.tj373__lianyou end
  local player, plan = ai.player, false
  if player:getHandcardNum() > player:getMaxCards() then
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
    end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if to and #cards >= 3 then plan = { to, table.slice(cards, 1, 4) } end
  end
  ai.mem.tj373__lianyou = plan
  return plan
end

tj373__lianyou:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = lianyouGive(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = lianyouGive(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj373__lianyou
