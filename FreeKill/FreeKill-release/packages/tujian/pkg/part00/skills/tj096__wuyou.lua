-- General: 武关羽 (tj096__wuguanyu)
-- Skill: 武佑 (tj096__wuyou)
-- adapted from tenyear/pkg/tenyear_sp/skills/wuyou.lua (GPL-3.0)
local tj096__wuyou = fk.CreateSkill {
  name = "tj096__wuyou",
  attached_skill_name = "tj096__wuyou&",
}

Fk:loadTranslationTable {
  ["tj096__wuyou"] = "武佑",
  [":tj096__wuyou"] = "出牌阶段限一次，你可以选择一张手牌并从五个随机非装备牌名中选择一个，此牌视为你选择牌名的牌且无距离和次数限制；其他角色的出牌阶段限一次，其可以交给你一张手牌，然后你可以从五个随机非装备牌名中选择一个并展示且交给其一张手牌，此牌视为你选择牌名的牌且无距离和次数限制。",

  ["#tj096__wuyou"] = "武佑：从五个随机牌名中选择，令一张手牌视为你声明的牌",
  ["#tj096__wuyou-declare"] = "武佑：将一张手牌交给 %dest 并令此牌视为声明的牌名",
  ["@@tj096__wuyou-inhand"] = "武佑",
}

tj096__wuyou:addAuxActiveSkill("tj096__wuyou_declare", {
  card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  interaction_helper = function(self, player)
    return UI.CardNameBox { choices = self.interaction_choices }
  end,
})

tj096__wuyou:addEffect("active", {
  prompt = "#tj096__wuyou",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj096__wuyou.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos and #effect.tos > 0 and effect.tos[1] or player
    local card_names = player:getMark("tj096__wuyou_names")
    if type(card_names) ~= "table" then
      card_names = {}
      local tmp_names = {}
      local card, index
      for _, name in ipairs(Fk:getAllCardNames("btd")) do -- every non-equip card name
        card = Fk.all_card_types[name]
        if not card.is_derived then
          index = table.indexOf(tmp_names, card.trueName)
          if index == -1 then
            table.insert(tmp_names, card.trueName)
            table.insert(card_names, { card.name })
          else
            table.insertIfNeed(card_names[index], card.name)
          end
        end
      end
      room:setPlayerMark(player, "tj096__wuyou_names", card_names)
    end
    if #card_names == 0 then return end
    card_names = table.map(room:tableRandomPick(card_names, 5), function(card_list)
      return room:tableRandomPick(card_list)
    end)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj096__wuyou_declare",
      prompt = "#tj096__wuyou-declare::" .. target.id,
      cancelable = true,
      extra_data = { interaction_choices = card_names }
    })
    if not success or dat==nil then return end
    local id = dat.cards[1]
    local card_name = dat.interaction
    if target == player then
      room:setCardMark(Fk:getCardById(id), "@@tj096__wuyou-inhand", card_name)
      Fk:filterCard(id, player)
    else
      player:showCards({ id })
      if player.dead or target.dead or not table.contains(player:getCardIds("h"), id) then return end
      room:moveCardTo(id, Player.Hand, target, fk.ReasonGive, tj096__wuyou.name, nil, true, player,
        { "@@tj096__wuyou-inhand", card_name })
    end
  end,
})

tj096__wuyou:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark("@@tj096__wuyou-inhand") ~= 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card:getMark("@@tj096__wuyou-inhand"), card.suit, card.number)
  end,
})

tj096__wuyou:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj096__wuyou-inhand") ~= 0
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and card:getMark("@@tj096__wuyou-inhand") ~= 0
  end,
})

tj096__wuyou:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not data.card:isVirtual() and data.card:getMark("@@tj096__wuyou-inhand") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI：出牌阶段总是发动；声明时把最不值钱的手牌变成五个牌名里最好用的一个。
-- 给其他角色（被“武佑&”找上）：友方照常给，敌方取消（白拿其一张牌）
local wuyou_rank = { "ex_nihilo", "snatch", "duel", "peach", "dismantlement", "slash", "fire__slash", "thunder__slash",
  "fire_attack", "savage_assault", "archery_attack", "analeptic", "amazing_grace", "iron_chain" }
tj096__wuyou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "PlayCard" then
      if #ai.player:getCardIds("h") == 0 then return end
      return { {}, {} }, 60
    end
    if ai.data[1] ~= "tj096__wuyou_declare" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3])) or ai.player
    if not ai:isFriend(to) then return nil end
    local choices = (ai.data[4] or {}).interaction_choices or {}
    if #choices == 0 then return nil end
    local pick, rank = nil, 999
    for _, name in ipairs(choices) do
      local r = table.indexOf(wuyou_rank, name)
      if name == "peach" and not to:isWounded() then r = -1 end
      if r > 0 and r < rank then pick, rank = name, r end
    end
    pick = pick or choices[1]
    local cards = ai.player:getCardIds("h")
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return nil end
    return { { cards[1] }, {}, pick }, 1
  end,
})

return tj096__wuyou
