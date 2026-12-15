-- General: 星袁术 (tj291__xingyuanshu) / Skill: 伪帝 (tj291__weidi) 的分发技能
-- 图鉴原创
local weidi_active = fk.CreateSkill {
  name = "tj291__weidi&",
}

Fk:loadTranslationTable{
  ["tj291__weidi&"] = "伪帝",
  [":tj291__weidi&"] = "出牌阶段，你可以交给星袁术一张装备牌，然后其可令你视为使用一张不计次数的未以此法使用过的基本牌。",

  ["#tj291__weidi&"] = "伪帝：交给星袁术一张装备牌，其可令你视为使用一张基本牌",
  ["#tj291__weidi-allow"] = "伪帝：是否令 %dest 视为使用一张不计次数的基本牌？",
  ["#tj291__weidi-use"] = "伪帝：视为使用一张不计次数的基本牌",
}

weidi_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj291__weidi&",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player.kingdom == "qun" and table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("tj291__weidi")
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj291__weidi")
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local lord = effect.tos[1]
    room:obtainCard(lord, effect.cards, true, fk.ReasonGive, player, "tj291__weidi")
    if player.dead or lord.dead then return end
    local used = player:getTableMark("tj291__weidi_names")
    local names = table.filter(Fk:getAllCardNames("b"), function(n) return not table.contains(used, n) end)
    if #names == 0 then return end
    if not room:askToSkillInvoke(lord, { skill_name = "tj291__weidi", prompt = "#tj291__weidi-allow::" .. player.id }) then return end
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = "tj291__weidi",
      prompt = "#tj291__weidi-use",
      cancelable = true,
      extra_data = { bypass_times = true, extraUse = true },
      skip = true,
    })
    if use then
      room:addTableMark(player, "tj291__weidi_names", use.card.name)
      room:useCard(use)
    end
  end,
})

-- AI：星袁术是队友时，把手里用不上的装备牌（同类装备栏已有装备）交给他
weidi_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    local lord = table.find(ai.room.alive_players, function(q)
      return q ~= p and q:hasSkill("tj291__weidi") and ai:isFriend(q)
    end)
    if not lord then return nil end
    local id = table.find(p:getCardIds("h"), function(c)
      local card = Fk:getCardById(c)
      return card.type == Card.TypeEquip and #p:getEquipments(card.sub_type) > 0
    end)
    if not id then return nil end
    return { { id }, { lord } }, 60
  end,
})

return weidi_active
