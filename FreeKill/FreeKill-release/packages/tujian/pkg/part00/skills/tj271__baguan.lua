-- General: 威吕布 (tj271__weilvbu)
-- Skill: 霸关 (tj271__baguan)
-- adapted from tenyear/pkg/tenyear_wei/skills/baguan.lua (GPL-3.0)
local tj271__baguan = fk.CreateSkill {
  name = "tj271__baguan",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj271__baguan"] = "霸关",
  [":tj271__baguan"] = "连招技（单目标牌+武器牌），你可以将至多X张手牌当作一张【杀】使用（X为你装备的武器牌的牌名字数）。此【杀】的基础伤害等于你以此法转化牌数，且造成伤害后你可以令一名角色获得X-1点护甲。",

  ["#tj271__baguan-use"] = "霸关：你可以将至多%arg张手牌当【杀】使用（伤害基数为你选择的牌数）",
  ["@@tj271__baguan"] = "霸关 +武器牌",
  ["#tj271__baguan-shield"] = "霸关：你可以令一名角色获得%arg点护甲",
}

tj271__baguan:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj271__baguan.name) and
      data.card.sub_type == Card.SubtypeWeapon and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[tj271__baguan.name] and
      table.contains(player:getEquipments(Card.SubtypeWeapon), data.card.id) and
      #player:getHandlyIds() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = data.card:getNameLength()
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = tj271__baguan.name,
      prompt = "#tj271__baguan-use:::"..n,
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      card_filter = {
        n = { 1, n },
        cards = player:getHandlyIds(),
      },
      skip = true,
    })
    if use then
      event:setCostData(self, {extra_data = use})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj271__baguan", 0)
    local use = event:getCostData(self).extra_data
    use.additionalDamage = #Card:getIdList(use.card) - 1
    use.extra_data = use.extra_data or {}
    use.extra_data.tj271__baguan_x = data.card:getNameLength()
    room:useCard(use)
  end,
})

local function getBaguanX(player, data)
  if data.card and table.contains(data.card.skillNames, "tj271__baguan") then
    local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event and use_event.data.from == player and use_event.data.extra_data then
      return use_event.data.extra_data.tj271__baguan_x
    end
  end
end

-- after this slash deals damage: a character may gain X-1 shield
tj271__baguan:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj271__baguan.name) then
      local x = getBaguanX(player, data)
      return x and x > 1
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = getBaguanX(player, data)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = tj271__baguan.name,
      prompt = "#tj271__baguan-shield:::" .. (x - 1),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to, choice = x - 1})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:changeShield(to, event:getCostData(self).choice)
  end,
})

tj271__baguan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj271__baguan.name, true) and
      not table.contains(data.card.skillNames, tj271__baguan.name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj271__baguan") > 0 and data.card.sub_type == Card.SubtypeWeapon then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[tj271__baguan.name] = true
    end
    --此技能的单目标牌为使用时的目标数为1，非牌面属性
    if data.tos and #data.tos == 1 then
      room:setPlayerMark(player, "@@tj271__baguan", 1)
    else
      room:setPlayerMark(player, "@@tj271__baguan", 0)
    end
  end,
})

-- AI：转化【杀】时尽量多用牌（伤害=牌数，不用【桃】），打收益最高的敌人；护甲给体力最少的友方
tj271__baguan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local extra = ai.data[4] or {}
    local x = (extra.card_filter and extra.card_filter.n and extra.card_filter.n[2]) or 1
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local ids = table.slice(cards, 1, math.min(x, #cards) + 1)
    local card = Fk:cloneCard("slash")
    card:addSubcards(ids)
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(card:getAvailableTargets(ai.player, extra)) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { ids, { best } }, best_val end
    return nil
  end,
})
tj271__baguan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp + p.shield < best.hp + best.shield) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

tj271__baguan:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj271__baguan", 0)
end)

return tj271__baguan
