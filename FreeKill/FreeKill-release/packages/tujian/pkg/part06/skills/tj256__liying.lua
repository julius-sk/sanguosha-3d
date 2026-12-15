-- General: tj256__ruiji (芮姬)  Skill: tj256__liying (俐影)
-- adapted from tenyear/tenyear_huicui/skills/lingyin.lua
local lingyin = fk.CreateSkill {
  name = "tj256__liying",
}

Fk:loadTranslationTable{
  ["tj256__liying"] = "俐影",
  [":tj256__liying"] = "出牌阶段开始时，你可以获得至多X张“妄”（X为游戏轮数）。若其余的“妄”颜色均相同，你本回合对其他角色造成的伤害+1且可以将装备牌当【决斗】使用。",

  ["#tj256__liying"] = "俐影：将一张装备牌当【决斗】使用",
  ["@@tj256__liying-turn"] = "俐影",
  ["#tj256__liying-invoke"] = "俐影：获得至多%arg张“妄”，若剩余“妄”颜色相同，你本回合对其他角色伤害+1且可以将装备牌当【决斗】使用",

}

lingyin:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "duel",
  prompt = "#tj256__liying",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("duel")
    card.skillName = lingyin.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@@tj256__liying-turn") > 0
  end,
  enabled_at_response = function (self, player, response)
    return not response and player:getMark("@@tj256__liying-turn") > 0
  end,
})

lingyin:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lingyin.name) and
      player.phase == Player.Play and #player:getPile("tj256__wang") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = room:getBanner("RoundCount")
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = n,
      pattern = ".|.|.|tj256__wang",
      prompt = "#tj256__liying-invoke:::" .. n,
      skill_name = lingyin.name,
      expand_pile = "tj256__wang",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.simpleClone(event:getCostData(self).cards)
    local colors = {}
    for _, id in ipairs(player:getPile("tj256__wang")) do
      if not table.contains(cards, id) then
        table.insertIfNeed(colors, Fk:getCardById(id).color)
      end
    end
    table.removeOne(colors, Card.NoColor)
    if #colors < 2 then
      room:setPlayerMark(player, "@@tj256__liying-turn", 1)
    end
    room:obtainCard(player, cards, true, fk.ReasonJustMove, player, lingyin.name)
  end,
})

lingyin:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj256__liying-turn") > 0 and data.to ~= player
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

-- AI ①: take as many “妄” as allowed, choosing them so that the ones left share one colour (damage +1 this turn)
lingyin:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local pile = ai.player:getPile("tj256__wang")
    local n = math.min(data.num or 1, #pile)
    if n <= 0 then return {}, 0 end
    if #pile <= n then return table.simpleClone(pile), 1 end
    local red = table.filter(pile, function(id) return Fk:getCardById(id).color == Card.Red end)
    local black = table.filter(pile, function(id) return Fk:getCardById(id).color == Card.Black end)
    local keep = #red >= #black and Card.Red or Card.Black
    -- take the off-colour cards first, then fill up with the kept colour
    local pick = table.filter(pile, function(id) return Fk:getCardById(id).color ~= keep end)
    for _, id in ipairs(pile) do
      if Fk:getCardById(id).color == keep then table.insert(pick, id) end
    end
    return table.slice(pick, 1, n + 1), 1
  end,
})
-- AI ②: 装备牌当【决斗】. Spare equips in hand first; an equipped weapon/horse only if the duel is clearly good;
-- never the equipped armour/treasure. The phase-start prompt above also lands here first: pass it on.
lingyin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    -- outside PlayCard, selecting a card for a filter_pattern view-as needs ClientInstance (absent on a server)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local best, best_val = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      local equipped = table.contains(player:getCardIds("e"), id)
      if not (equipped and (c.sub_type == Card.SubtypeArmor or c.sub_type == Card.SubtypeTreasure)) then
        local cost = equipped and 120 or ai:getCardValue(id, "keep_value") / 5
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = targets, card = card }
              end) - cost
              if v > best_val then best, best_val = { { id }, targets }, v end
            end
          end
          ai:unSelectAllTargets()
        end
        ai:selectCard(id, false)
      end
    end
    return best, best_val
  end,
})

return lingyin
