-- General: 顾雍 (tj221__guyong)
-- Skill: 举才 (tj221__jucai) -- active part attached to the other players
-- original (layout after shzl/pkg/wind/skills/huangtian_active.lua)

local jucai_active = fk.CreateSkill{
  name = "tj221__jucai_active&",
}

Fk:loadTranslationTable{
  ["tj221__jucai_active&"] = "举才",
  [":tj221__jucai_active&"] = "出牌阶段限一次，你可以交给拥有“举才”的角色一张牌，然后其可以使用此牌，并令你本回合的攻击范围+X（X为其装备区里的牌数）。若此牌是装备牌/此牌造成了伤害，其与你各获得1点护甲/各摸两张牌。",

  ["#tj221__jucai_active"] = "举才：交给拥有“举才”的角色一张牌，其可以使用之",
  ["#tj221__jucai-use"] = "举才：你可以使用 %dest 交给你的这张牌",
}

jucai_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj221__jucai_active",
  mute = true,
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return not player:isNude() and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p:hasSkill("tj221__jucai") and
          not table.contains(player:getTableMark("tj221__jucai_used-phase"), p.id)
      end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj221__jucai") and
      not table.contains(player:getTableMark("tj221__jucai_used-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = effect.cards[1]
    room:addTableMark(player, "tj221__jucai_used-phase", target.id)
    room:notifySkillInvoked(target, "tj221__jucai", "support")
    target:broadcastSkillInvoke("tj221__jucai")
    room:moveCardTo(id, Card.PlayerHand, target, fk.ReasonGive, "tj221__jucai", nil, false, player)
    if target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local card = Fk:getCardById(id)
    local use = room:askToUseRealCard(target, {
      pattern = { id },
      skill_name = "tj221__jucai",
      prompt = "#tj221__jucai-use::"..player.id,
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
    if not use then return end
    local is_equip = card.type == Card.TypeEquip
    local damaged = use.damageDealt ~= nil and next(use.damageDealt) ~= nil
    if not player.dead and not target.dead then
      local x = #target:getCardIds("e")
      if x > 0 then
        room:addPlayerMark(player, "@tj221__jucai-turn", x)
      end
    end
    if is_equip then
      for _, p in ipairs({ target, player }) do
        if not p.dead then
          room:changeShield(p, 1)
        end
      end
    end
    if damaged then
      for _, p in ipairs({ target, player }) do
        if not p.dead then
          p:drawCards(2, "tj221__jucai")
        end
      end
    end
  end,
})

-- AI（其他角色）：只交给队友顾雍。优先交一张顾雍对应装备栏空着的装备牌（其装上后双方各得护甲），
-- 其次手牌不少于 3 张时交一张伤害牌（【杀】【决斗】【火攻】，造成伤害后各摸两张）。
-- 顾雍被要求使用这张牌（userealcard_skill）时，引擎会先找到这里，转交给那一层。
local damage_cards = { slash = true, duel = true, fire_attack = true }
jucai_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then to = p break end
    end
    if not to then return nil end
    local hand = ai.player:getCardIds("h")
    local fallback
    for _, id in ipairs(hand) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeEquip and to:getEquipment(card.sub_type) == nil and
        to:canMoveCardIntoEquip(id, false) then
        return { { id }, { to } }, 40
      elseif damage_cards[card.trueName] and #hand >= 3 then
        fallback = fallback or id
      end
    end
    if fallback then return { { fallback }, { to } }, 20 end
    return nil
  end,
})

return jucai_active
