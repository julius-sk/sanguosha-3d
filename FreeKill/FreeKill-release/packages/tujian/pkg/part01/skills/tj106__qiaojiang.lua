-- General: tj106__jiehuangyueying (界黄月英)  Skill: tj106__qiaojiang (巧匠)
-- original; combo bookkeeping follows tenyear/pkg/tenyear_wei/skills/baguan.lua (GPL-3.0)
-- 【移花接木】 = graft_flower (packages/tujian/pkg/cards); 【树上开花】 = bogus_flower (gamemode 用间牌).
local skill = fk.CreateSkill {
  name = "tj106__qiaojiang",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj106__qiaojiang"] = "巧匠",
  [":tj106__qiaojiang"] = "连招技，（即时牌+非即时牌）你可以将一张手牌当【移花接木】或【树上开花】使用。",

  ["#tj106__qiaojiang-use"] = "巧匠：你可以将一张手牌当【移花接木】或【树上开花】使用",
  ["@@tj106__qiaojiang"] = "巧匠 +非即时牌",
}

-- Card names this skill may convert to (only those that exist in the loaded packages).
local function availableNames()
  local ret = {}
  for _, name in ipairs({ "graft_flower", "bogus_flower" }) do
    if Fk.all_card_types[name] then
      table.insert(ret, name)
    end
  end
  return ret
end

---@param card Card
local function isInstant(card)
  return card.type == Card.TypeBasic or card:isCommonTrick()
end

skill:addEffect(fk.CardUseFinished, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[skill.name] and
      not player:isKongcheng() and #availableNames() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local names = availableNames()
    local use = room:askToUseVirtualCard(player, {
      name = #names == 1 and names[1] or names,
      skill_name = skill.name,
      prompt = "#tj106__qiaojiang-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      card_filter = {
        n = 1,
        cards = player:getCardIds("h"),
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

skill:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name, true) and
      not table.contains(data.card.skillNames, skill.name)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local instant = isInstant(data.card)
    if player:getMark("@@tj106__qiaojiang") > 0 and not instant then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[skill.name] = true
    end
    room:setPlayerMark(player, "@@tj106__qiaojiang", instant and 1 or 0)
  end,
})

-- AI：用最不值钱的一张手牌（不用【桃】/【无懈可击】）当【移花接木】，对牌最多的敌人使用；
-- 没有合适的敌人就不发动（【树上开花】要少一张牌，不值）。
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local choices = (ai.data[4] or {}).choices or {}
    if not table.contains(choices, "graft_flower") then return nil end
    local cards = table.filter(ai.player:getCardIds("h"), function(id)
      local n = Fk:getCardById(id).trueName
      return n ~= "peach" and n ~= "nullification"
    end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local card = Fk:cloneCard("graft_flower")
    card.skillName = self.skill_name
    card:addSubcard(cards[1])
    local best
    for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
      if ai:isEnemy(p) and #p:getCardIds("he") >= 2 and not ai.player:isProhibited(p, card) and
        (not best or #p:getCardIds("he") > #best:getCardIds("he")) then
        best = p
      end
    end
    if not best then return nil end
    return { { cards[1] }, { best }, "graft_flower" }, 1
  end,
})

skill:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj106__qiaojiang", 0)
end)

return skill
