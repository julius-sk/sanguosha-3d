-- General: tj074__zhoubuyi (周不疑)  Skill: 四论
-- adapted from tenyear/pkg/tenyear_huicui/skills/silun.lua

local silun = fk.CreateSkill {
  name = "tj074__silun",
}

Fk:loadTranslationTable{
  ["tj074__silun"] = "四论",
  [":tj074__silun"] = "准备阶段或当你受到伤害后，你可以摸四张牌，然后将四张牌依次置于场上或牌堆两端，装备区的牌数因此变化的角色复原其武将牌。",

  ["#tj074__silun-card"] = "四论：将一张牌置于场上、牌堆顶或牌堆底（第%arg张/共4张）",
  ["tj074__silun_field"] = "场上",
  ["tj074__silun_active"] = "四论",
}

silun:addAuxActiveSkill("tj074__silun_active", {
  card_num = 1,
  max_target_num = 1,
  interaction = UI.ComboBox { choices = { "tj074__silun_field", "Top", "Bottom" } },
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      if self.interaction.data == "tj074__silun_field" then
        local card = Fk:getCardById(to_select)
        return card.type == Card.TypeEquip or card.sub_type == Card.SubtypeDelayedTrick
      end
      return true
    end
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected == 0 and self.interaction.data == "tj074__silun_field" and #selected_cards == 1 then
      local card = Fk:getCardById(selected_cards[1])
      if card.type == Card.TypeEquip then
        return to_select:hasEmptyEquipSlot(card.sub_type)
      elseif card.sub_type == Card.SubtypeDelayedTrick then
        return not to_select:isProhibited(to_select, card) and not to_select:hasDelayedTrick(card.name)
      end
    end
    return false
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards == 1 then
      if self.interaction.data == "tj074__silun_field" then
        return #selected == 1
      else
        return #selected == 0
      end
    end
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(4, silun.name)
    for i = 1, 4, 1 do
      if player.dead or player:isNude() then return end
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "tj074__silun_active",
        prompt = "#tj074__silun-card:::" .. i,
        cancelable = false,
      })
      if not (success and dat) then
        dat = {}
        dat.cards = { player:getCardIds("he")[1] }
        dat.interaction = "Top"
      end
      local reset = table.contains(player:getCardIds("e"), dat.cards[1])
      if dat.interaction == "tj074__silun_field" then
        local to = dat.targets[1]
        local card = Fk:getCardById(dat.cards[1])
        if card.type == Card.TypeEquip then
          room:moveCardIntoEquip(to, dat.cards, silun.name, false, player)
          if reset and not player.dead then
            player:reset()
          end
          if not to.dead then
            to:reset()
          end
        elseif card.sub_type == Card.SubtypeDelayedTrick then
          room:moveCardTo(card, Card.PlayerJudge, to, fk.ReasonPut, silun.name, nil, true, player)
          if reset and not player.dead then
            player:reset()
          end
        end
      else
        local drawPilePosition = 1
        if dat.interaction == "Bottom" then
          drawPilePosition = -1
        end
        room:moveCards({
          ids = dat.cards,
          from = player,
          toArea = Card.DrawPile,
          moveReason = fk.ReasonPut,
          skillName = silun.name,
          drawPilePosition = drawPilePosition,
          moveVisible = true,
        })
        if reset and not player.dead then
          player:reset()
        end
      end
    end
  end,
}

silun:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(silun.name) and player.phase == Player.Start
  end,
  on_use = spec.on_use,
})

silun:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(silun.name)
  end,
  on_use = spec.on_use,
})

silun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 放牌（不可取消，问四次）：延时锦囊放敌人判定区 > 手里的装备放到空槽的友方（先自己）> 最便宜的牌放牌堆底
silun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj074__silun_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local player = ai.player
    local hand = player:getCardIds("h")
    local others = ai.room:getOtherPlayers(player, false)
    for _, id in ipairs(hand) do
      local c = Fk:getCardById(id)
      if c.sub_type == Card.SubtypeDelayedTrick and c.name ~= "lightning" then
        for _, p in ipairs(others) do
          if ai:isEnemy(p) and not p:isProhibited(p, c) and not p:hasDelayedTrick(c.name) then
            return { { id }, { p }, "tj074__silun_field" }, 1
          end
        end
      end
    end
    local friends = { player }
    for _, p in ipairs(others) do
      if ai:isFriend(p) then table.insert(friends, p) end
    end
    for _, id in ipairs(hand) do
      local c = Fk:getCardById(id)
      if c.type == Card.TypeEquip then
        for _, p in ipairs(friends) do
          if p:hasEmptyEquipSlot(c.sub_type) and #p:getEquipments(c.sub_type) == 0 then
            return { { id }, { p }, "tj074__silun_field" }, 1
          end
        end
      end
    end
    local cards = #hand > 0 and table.simpleClone(hand) or player:getCardIds("he")
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, {}, "Bottom" }, 1
  end,
})

return silun
