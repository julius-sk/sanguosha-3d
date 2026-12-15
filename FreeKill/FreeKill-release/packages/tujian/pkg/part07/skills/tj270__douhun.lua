-- General: 界吕布 (tj270__jielvbu) / Skill: 斗魂 (tj270__douhun)
-- 图鉴原创
local douhun = fk.CreateSkill{
  name = "tj270__douhun",
}

Fk:loadTranslationTable{
  ["tj270__douhun"] = "斗魂",
  [":tj270__douhun"] = "①判定阶段开始时，你可以弃置两张手牌，然后弃置你判定区的所有牌②摸牌阶段开始时，你可以随机获得牌堆里的一张【杀】③当你使用【杀】或【决斗】时，你可以弃置一/两张基本牌，额外指定一/两个目标。",

  ["#tj270__douhun-judge"] = "斗魂：你可以弃置两张手牌，然后弃置你判定区的所有牌",
  ["#tj270__douhun-slash"] = "斗魂：你可以随机获得牌堆里的一张【杀】",
  ["#tj270__douhun-extra"] = "斗魂：你可以弃置一/两张基本牌，为%arg额外指定等量个目标",
}

douhun:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(douhun.name) then return end
    if player.phase == Player.Judge then
      return #player:getCardIds("j") > 0 and player:getHandcardNum() > 1
    elseif player.phase == Player.Draw then
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Judge then
      local cards = room:askToDiscard(player, {
        min_num = 2, max_num = 2, include_equip = false,
        skill_name = douhun.name, prompt = "#tj270__douhun-judge", cancelable = true, skip = true,
      })
      if #cards == 2 then
        event:setCostData(self, { cards = cards })
        return true
      end
    else
      return room:askToSkillInvoke(player, { skill_name = douhun.name, prompt = "#tj270__douhun-slash" })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Judge then
      room:throwCard(event:getCostData(self).cards, douhun.name, player, player)
      if not player.dead and #player:getCardIds("j") > 0 then
        room:throwCard(player:getCardIds("j"), douhun.name, player, player)
      end
    else
      local ids = room:getCardsFromPileByRule("slash", 1, "drawPile")
      if #ids > 0 then
        room:obtainCard(player, ids, true, fk.ReasonJustMove, player, douhun.name)
      end
    end
  end,
})

douhun:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(douhun.name) and
      (data.card.trueName == "slash" or data.card.trueName == "duel") and
      #data:getExtraTargets({ bypass_distances = false }) > 0 and
      table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).type == Card.TypeBasic and not player:prohibitDiscard(id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local basics = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).type == Card.TypeBasic and not player:prohibitDiscard(id)
    end)
    local extra = data:getExtraTargets({ bypass_distances = false })
    local n = math.min(2, #basics, #extra)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1, max_num = n, min_card_num = 1, max_card_num = n, equal = true,
      targets = extra,
      pattern = tostring(Exppattern{ id = basics }),
      skill_name = douhun.name,
      prompt = "#tj270__douhun-extra:::" .. data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if #tos > 0 and #tos == #cards then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local cost = event:getCostData(self)
    player.room:throwCard(cost.cards, douhun.name, player, player)
    for _, p in ipairs(cost.tos) do
      data:addTarget(p)
    end
  end,
})

-- ② 随机拿一张【杀】：纯收益
douhun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- ① 判定区有【乐不思蜀】/【兵粮寸断】时才花两张最不值钱的手牌清掉
douhun:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    if ai.player:getHandcardNum() < 3 or not table.find(ai.player:getCardIds("j"), function(id)
      local name = (ai.player:getVirtualEquip(id) or Fk:getCardById(id)).trueName
      return name == "indulgence" or name == "supply_shortage"
    end) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, 3), 1
  end,
})
-- ③ 弃不值钱的基本牌（不弃【桃】），给【杀】/【决斗】追加敌方目标
local function douhunPlan(ai)
  if ai.mem.tj270__douhun ~= nil then return ai.mem.tj270__douhun end
  local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  ai:sortCards(cards, "keep_value")
  local enemies = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
  table.sort(enemies, function(a, b) return a.hp < b.hp end)
  local n = math.min(2, #cards, #enemies)
  local plan = n > 0 and { table.slice(enemies, 1, n + 1), table.slice(cards, 1, n + 1) } or false
  ai.mem.tj270__douhun = plan
  return plan
end
douhun:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = douhunPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = douhunPlan(ai)
    if not plan then return nil, 0 end
    return plan[1], 1
  end,
})

return douhun
