-- General: tj005__jiezhangliao (界张辽)  Skill: tj005__tuxi (突袭)
-- adapted from mobile/pkg/mobile_mougong/skills/tuxi.lua (GPL-3.0)
local skill = fk.CreateSkill {
  name = "tj005__tuxi",
}

Fk:loadTranslationTable{
  ["tj005__tuxi"] = "突袭",
  [":tj005__tuxi"] = "每轮限四次，当你不因此技能获得牌后，你可将其中任意数量的牌置入弃牌堆，然后获取至多 X 名其他角色各一张手牌（X 为你此次置入弃牌堆的牌数）。",

  ["#tj005__tuxi"] = "突袭：你可以将获得的牌置入弃牌堆，获得至多等量其他角色各一张手牌",
  ["#tj005__tuxi_active"] = "突袭",
}

skill:addAuxActiveSkill("#tj005__tuxi_active", {
  min_card_num = 1,
  min_target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return table.contains(self.optional_cards or {}, to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected < #selected_cards and player ~= to_select and not to_select:isKongcheng()
  end,
})

skill:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  times = function(self, player)
    return 4 - player:usedSkillTimes(skill.name, Player.HistoryRound)
  end,
  can_trigger = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(skill.name) and player:usedSkillTimes(skill.name, Player.HistoryRound) < 4 then
      local ids = {}
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= skill.name then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        end
      end
      ids = room.logic:moveCardsHoldingAreaCheck(ids)
      if #ids > 0 and table.find(room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end) then
        event:setCostData(self, ids)
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local _, ret = player.room:askToUseActiveSkill(player, {
      skill_name = "#tj005__tuxi_active",
      prompt = "#tj005__tuxi",
      cancelable = true,
      extra_data = { optional_cards = event:getCostData(self) },
    })
    if ret and #ret.cards > 0 and #ret.targets > 0 then
      player.room:sortByAction(ret.targets)
      event:setCostData(self, { cards = ret.cards, tos = ret.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local costData = event:getCostData(self)
    room:moveCardTo(costData.cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, skill.name, nil, true, player)
    for _, to in ipairs(costData.tos) do
      if player.dead then break end
      if not to.dead and not to:isKongcheng() then
        local cid = room:askToChooseCard(player, {
          target = to,
          flag = "h",
          skill_name = skill.name,
        })
        if cid then
          room:obtainCard(player, cid, false, fk.ReasonPrey, player, skill.name)
        end
      end
    end
  end,
})

-- AI (asked via #tj005__tuxi_active while this skill pays its cost): swap the cheapest just-gained cards
-- (never a peach) for one hand card from each of up to that many enemies.
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "#tj005__tuxi_active" then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    local enemies = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end)
    table.sort(enemies, function(a, b) return a:getHandcardNum() > b:getHandcardNum() end)
    local n = math.min(#cards, #enemies)
    if n == 0 then return nil end
    return { table.slice(cards, 1, n + 1), table.slice(enemies, 1, n + 1) }, 50 * n
  end,
})

return skill
