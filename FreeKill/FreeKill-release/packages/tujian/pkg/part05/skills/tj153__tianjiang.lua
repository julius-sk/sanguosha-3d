-- 谋蒲元 (tj153__moupuyuan) / 天匠 (tj153__tianjiang)
-- adapted from tenyear/pkg/tenyear_huicui/skills/tianjiang.lua (FreeKill community package, GPL-3.0)

local tj153__tianjiang = fk.CreateSkill {
  name = "tj153__tianjiang",
}

Fk:loadTranslationTable{
  ["tj153__tianjiang"] = "天匠",
  [":tj153__tianjiang"] = "游戏开始时，你获得牌堆中两张副类别不同的装备牌并置入你的装备区；出牌阶段或当你受到伤害后，你可以将你装备区里的牌置入其他角色的装备区（替换原有装备），若此牌为“铸刃”装备，你摸两张牌。",

  ["#tj153__tianjiang"] = "天匠：将一张装备移给其他角色（替换原装备），若移动“铸刃”装备，你摸两张牌",

}

tj153__tianjiang:addEffect("active", {
  anim_type = "support",
  prompt = "#tj153__tianjiang",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return #player:getCardIds("e") > 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("e"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and #selected_cards == 1 and to_select:canMoveCardIntoEquip(selected_cards[1])
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = Fk:getCardById(effect.cards[1])
    room:moveCardIntoEquip(target, effect.cards, tj153__tianjiang.name, true, player)
    if not player.dead and table.contains({
      "red_spear",
      "quenched_blade",
      "poisonous_dagger",
      "water_sword",
      "thunder_blade",
    }, card.name) then
      player:drawCards(2, tj153__tianjiang.name)
    end
  end,
})

-- after you are damaged: same as the play-phase effect
tj153__tianjiang:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj153__tianjiang.name) and #player:getCardIds("e") > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = tostring(Exppattern{ id = player:getCardIds("e") }),
      skill_name = tj153__tianjiang.name,
      prompt = "#tj153__tianjiang",
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 and tos[1]:canMoveCardIntoEquip(cards[1]) then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local card = Fk:getCardById(dat.cards[1])
    room:moveCardIntoEquip(dat.tos[1], dat.cards, tj153__tianjiang.name, true, player)
    if not player.dead and table.contains({
      "red_spear",
      "quenched_blade",
      "poisonous_dagger",
      "water_sword",
      "thunder_blade",
    }, card.name) then
      player:drawCards(2, tj153__tianjiang.name)
    end
  end,
})

tj153__tianjiang:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj153__tianjiang.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local equipMap = {}
    for _, id in ipairs(room.draw_pile) do
      local sub_type = Fk:getCardById(id).sub_type
      if Fk:getCardById(id).type == Card.TypeEquip and player:canMoveCardIntoEquip(id, false) then
        local list = equipMap[tostring(sub_type)] or {}
        table.insert(list, id)
        equipMap[tostring(sub_type)] = list
      end
    end
    local sub_types = {}
    for k, _ in pairs(equipMap) do
      table.insert(sub_types, k)
    end
    table.sort(sub_types) -- pairs() order is not deterministic; sort so a seed reproduces the same game
    sub_types = room:tableRandomPick(sub_types, 2)
    local cards = {}
    for _, sub_type in ipairs(sub_types) do
      table.insert(cards, room:tableRandomPick(equipMap[sub_type]))
    end
    if #cards > 0 then
      room:moveCardIntoEquip(player, cards, tj153__tianjiang.name, false, player)
    end
  end,
})

-- AI：只把“铸刃”武器移给队友（摸两张；优先给没有武器的队友），普通装备留着自己用。
local ZHUREN_WEAPONS = { "red_spear", "quenched_blade", "poisonous_dagger", "water_sword", "thunder_blade" }
local function tianjiangPlan(ai)
  local player = ai.player
  local best, best_v = nil, 0
  for _, id in ipairs(player:getCardIds("e")) do
    if table.contains(ZHUREN_WEAPONS, Fk:getCardById(id).name) then
      for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
        if ai:isFriend(p) and p:canMoveCardIntoEquip(id) then
          local v = #p:getEquipments(Card.SubtypeWeapon) == 0 and 2 or 1
          if v > best_v then best, best_v = { id, p }, v end
        end
      end
    end
  end
  return best
end

tj153__tianjiang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local plan = tianjiangPlan(ai)
    if not plan then return nil end
    return { { plan[1] }, { plan[2] } }, 120
  end,
})
tj153__tianjiang:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = tianjiangPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
  choose_players = function(self, ai)
    local plan = tianjiangPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
})

return tj153__tianjiang
