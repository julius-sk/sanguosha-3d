-- General: 谋刘禅 (tj111__mouliuchan)
-- Skill: 归汉 (tj111__guihan)
-- adapted from overseas/pkg/overseas_if/skills/guihanh.lua (GPL-3.0)
local guihan = fk.CreateSkill {
  name = "tj111__guihan",
}

Fk:loadTranslationTable{
  ["tj111__guihan"] = "归汉",
  [":tj111__guihan"] = "出牌阶段限一次，你可以选择至多三名有手牌的其他角色，然后展示牌堆顶的一张牌，这些角色各选择一项：1.将一张类别相同的牌置于牌堆顶；2.失去1点体力。若如此做，你选择一项：1.摸X张牌；2.获得牌堆顶第X+1张牌开始的两张牌（X为以此法置于牌堆顶的牌数）。",

  ["#tj111__guihan"] = "归汉：选择至多三名角色，这些角色选择将一张牌置于牌堆顶或失去1点体力",
  ["#tj111__guihan-ask"] = "归汉：将一张%arg置于牌堆顶，或点“取消”失去1点体力",
  ["tj111__guihan_opt1"] = "摸%arg张牌",
  ["tj111__guihan_opt2"] = "获得牌堆第%arg张开始的两张牌",
}

guihan:addEffect("active", {
  anim_type = "control",
  card_num = 0,
  min_target_num = 1,
  max_target_num = 3,
  prompt = "#tj111__guihan",
  can_use = function(self, player)
    return player:usedSkillTimes(guihan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected < 3 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local c = room:getNCards(1)
    local type = Fk:getCardById(c[1]):getTypeString()
    room:turnOverCardsFromDrawPile(player, c, guihan.name, true)
    room:sortByAction(effect.tos)
    local n = 0
    for _, target in ipairs(effect.tos) do
      if not target.dead then
        local card = room:askToCards(target, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = guihan.name,
          cancelable = true,
          pattern = ".|.|.|.|.|" .. type,
          prompt = "#tj111__guihan-ask:::" .. type,
        })
        if #card > 0 then
          n = n + 1
          room:moveCards({
            ids = card,
            from = target,
            toArea = Card.DrawPile,
            moveReason = fk.ReasonPut,
            skillName = guihan.name,
            moveVisible = true,
            drawPilePosition = 1,
          })
        else
          room:loseHp(target, 1, guihan.name)
        end
      end
    end
    room:cleanProcessingArea(c)
    if player.dead then return end
    local choices = {"tj111__guihan_opt2:::"..(n + 1)}
    if n > 0 then
      table.insert(choices, 1, "tj111__guihan_opt1:::" .. n)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = guihan.name,
    })
    if choice:startsWith("tj111__guihan_opt1") then
      player:drawCards(n, guihan.name)
    else
      local ids = {}
      if #room.draw_pile > n then
        table.insert(ids, room.draw_pile[n + 1])
      end
      if #room.draw_pile > n + 1 then
        table.insert(ids, room.draw_pile[n + 2])
      end
      if #ids == 0 then return end
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, guihan.name, nil, false, player)
    end
  end,
})

-- AI：点至多三名有手牌的敌人（各自要么交一张牌到牌堆顶、要么失去1点体力）；
-- 被点的角色：有同类别的牌就交最不值钱的一张（失去体力更亏）；
-- 结算选项：放上去的牌≥2张时摸这些（看过的）牌，否则拿后面两张
guihan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #tos == 0 then return end
    tos = table.slice(tos, 1, math.min(3, #tos) + 1)
    return { {}, tos }, 60 * #tos
  end,
})
guihan:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    if Fk:getCardById(cards[1]).trueName == "peach" and ai.player.hp > 2 then return {}, 0 end
    return { cards[1] }, 1
  end,
})
guihan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj111__guihan_opt1") then
        local n = tonumber(c:split(":")[4]) or 0
        if n >= 2 then return { c }, 1 end
      end
    end
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj111__guihan_opt2") then return { c }, 1 end
    end
    return { ai.data[1][1] }, 0
  end,
})

return guihan
