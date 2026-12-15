-- General: 孙寒华 (tj251__sunhanhua) / Skill: 汇灵 (tj251__huiling)
-- original
local huiling = fk.CreateSkill {
  name = "tj251__huiling",
}

Fk:loadTranslationTable{
  ["tj251__huiling"] = "汇灵",
  [":tj251__huiling"] = "每个回合限一次，当你获得牌时，你可以弃置X张字数相同且该字数本轮未因此法选择过的牌，然后摸2X张牌。（X不大于你的体力上限）",

  ["tj251__huiling_active"] = "汇灵",
  ["#tj251__huiling-invoke"] = "汇灵：你可以弃置至多%arg张牌名字数相同的牌（该字数本轮未选择过），然后摸两倍的牌",
  ["@tj251__huiling-round"] = "汇灵",
}

huiling:addAuxActiveSkill("tj251__huiling_active", {
  target_num = 0,
  min_card_num = 1,
  card_filter = function(self, player, to_select, selected)
    if #selected >= player.maxHp or player:prohibitDiscard(to_select) then return false end
    local n = Fk:getCardById(to_select):getNameLength()
    if table.contains(player:getTableMark("@tj251__huiling-round"), n) then return false end
    return #selected == 0 or Fk:getCardById(selected[1]):getNameLength() == n
  end,
})

huiling:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(huiling.name) and player:usedSkillTimes(huiling.name, Player.HistoryTurn) == 0 and
      not player:isNude() then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= huiling.name then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "tj251__huiling_active",
      prompt = "#tj251__huiling-invoke:::"..player.maxHp,
      cancelable = true,
    })
    if success and dat and #dat.cards > 0 then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:addTableMarkIfNeed(player, "@tj251__huiling-round", Fk:getCardById(cards[1]):getNameLength())
    room:throwCard(cards, huiling.name, player, player)
    if not player.dead then
      player:drawCards(2 * #cards, huiling.name)
    end
  end,
})

-- AI: 弃 X 摸 2X 是纯赚：取同字数（本轮没选过）最多的一组手牌（不弃【桃】），至多体力上限张
huiling:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj251__huiling_active" then return nil end
    local groups = {}
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      if c.trueName ~= "peach" and table.contains(ai.player:getCardIds("h"), id) then
        local n = c:getNameLength()
        groups[n] = groups[n] or {}
        table.insert(groups[n], id)
      end
    end
    local best
    for _, ids in pairs(groups) do
      if not best or #ids > #best then best = ids end
    end
    if not best then return nil end
    ai:sortCards(best, "keep_value")
    return { table.slice(best, 1, math.min(#best, ai.player.maxHp) + 1), {} }, 1
  end,
})

return huiling
