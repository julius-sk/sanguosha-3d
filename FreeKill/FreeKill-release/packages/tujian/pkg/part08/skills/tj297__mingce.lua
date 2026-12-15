-- General: 谋陈宫 (tj297__mouchengong)
-- Skill: 明策 (tj297__mingce)
-- adapted from tenyear/pkg/tenyear_ex/skills/mingce.lua

local mingce = fk.CreateSkill {
  name = "tj297__mingce",
}

Fk:loadTranslationTable{
  ["tj297__mingce"] = "明策",
  [":tj297__mingce"] = "出牌阶段限一次，你可以交给一名其他角色一张装备牌或【杀】，并选择另一名角色，令其选择一项：1.视为对你选择的角色使用一张【杀】，若此【杀】造成过伤害，你与其各摸一张牌；2.令你与其各摸一张牌。",

  ["#tj297__mingce"] = "明策：将一张装备牌或【杀】交给一名角色，然后选择第二名角色",
  ["#tj297__mingce1"] = "明策：将一张装备牌或【杀】交给 %src，选择第二名角色",
  ["#tj297__mingce2"] = "明策：将一张装备牌或【杀】交给 %src，其选择视为对 %dest 使用【杀】或与你各摸一张牌",
  ["tj297__mingce_slash"] = "视为对%dest使用【杀】",
  ["tj297__mingce_draw"] = "与%src各摸一张牌",

}

mingce:addEffect("active", {
  anim_type = "support",
  prompt = function (self, player, selected_cards, selected_targets)
    if #selected_targets == 0 then
      return "#tj297__mingce"
    elseif #selected_targets == 1 then
      return "#tj297__mingce1:"..selected_targets[1].id
    elseif #selected_targets == 2 then
      return "#tj297__mingce2:"..selected_targets[1].id..":"..selected_targets[2].id
    end
  end,
  card_num = 1,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(mingce.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and (Fk:getCardById(to_select).trueName == "slash" or Fk:getCardById(to_select).type == Card.TypeEquip)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      return to_select ~= player
    elseif #selected == 1 and selected[1] ~= player then
      return true
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local to = effect.tos[2]
    room:obtainCard(target, effect.cards, true, fk.ReasonGive, player, mingce.name)
    if target.dead then return end
    if not to.dead then
      local choice = room:askToChoice(target, {
        choices = {"tj297__mingce_slash::"..to.id, "tj297__mingce_draw:"..player.id},
        skill_name = mingce.name,
      })
      if choice:startsWith("tj297__mingce_slash") then
        local use = room:useVirtualCard("slash", nil, target, to, mingce.name, true)
        if not (use and use.damageDealt) then return end
      end
    end
    if not player.dead then
      player:drawCards(1, mingce.name)
    end
    if not target.dead then
      target:drawCards(1, mingce.name)
    end
  end,
})

-- 把最不值钱的【杀】/装备（优先手牌）交给友方，第二名选体力最少的敌人
mingce:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    local hand = table.filter(cards, function(id) return table.contains(player:getCardIds("h"), id) end)
    local card = hand[1] or cards[1]
    local friend, enemy
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isFriend(p) and (not friend or p:getHandcardNum() < friend:getHandcardNum()) then friend = p end
      if ai:isEnemy(p) and (not enemy or p.hp < enemy.hp) then enemy = p end
    end
    if not (friend and enemy) then return end
    local v = ai:getBenefitOfEvents(function(logic)
      logic:drawCards(player, 1, self.skill_name)
      logic:drawCards(friend, 1, self.skill_name)
    end)
    return { { card }, { friend, enemy } }, v
  end,
})
-- 被交牌的一方：第二名角色是敌人就出【杀】（造成伤害也会摸牌），否则摸牌
mingce:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj297__mingce_slash") then
        local to = ai.room:getPlayerById(tonumber(c:split(":")[3]))
        if to and ai:isEnemy(to) then return { c }, 1 end
      end
    end
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj297__mingce_draw") then return { c }, 1 end
    end
    return { ai.data[1][1] }, 0
  end,
})

return mingce
