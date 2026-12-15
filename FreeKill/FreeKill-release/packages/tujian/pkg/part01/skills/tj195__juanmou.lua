-- General: tj195__mouluxun (谋陆逊)  Skill: tj195__juanmou (隽谋)
-- adapted from tenyear/pkg/tenyear_mou/skills/junmou.lua (GPL-3.0), effects rewritten for this rule text
local skill = fk.CreateSkill {
  name = "tj195__juanmou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj195__juanmou"] = "隽谋",
  [":tj195__juanmou"] = "转换技，①游戏开始时，你可以选择此技能的阴阳状态；②当一张目标包含你的即时牌结算结束后，你可以摸一张牌并选择一张手牌：阳：此牌视为无次数限制的火【杀】；阴：重铸此牌，然后横置一名角色。",

  ["#tymou_switch-choice"] = "%arg：选择阴阳状态",
  ["tymou_switch"] = "%arg（%arg2）",
  ["#tj195__juanmou-invoke_yang"] = "隽谋：你可以摸一张牌并选择一张手牌，此牌视为无次数限制的火【杀】",
  ["#tj195__juanmou-invoke_yin"] = "隽谋：你可以摸一张牌并重铸一张手牌，然后横置一名角色",
  ["#tj195__juanmou-card_yang"] = "隽谋：选择一张手牌，此牌视为无次数限制的火【杀】",
  ["#tj195__juanmou-card_yin"] = "隽谋：选择一张手牌重铸",
  ["#tj195__juanmou-choose"] = "隽谋：横置一名角色",
  ["@@tj195__juanmou_slash-inhand"] = "隽谋",
}

-- inlined from utility/utility.lua (Utility.SetSwitchSkillState, GPL-3.0)
local function setSwitchSkillState(player, skill_name, switch_state)
  if player:getSwitchSkillState(skill_name, true) == switch_state then
    player.room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. skill_name, switch_state)
    player:setSkillUseHistory(skill_name, 0, Player.HistoryGame)
  end
end

skill:addEffect(fk.CardUseFinished, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and table.contains(data.tos or {}, player) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_cost = function(self, event, target, player, data)
    local state = player:getSwitchSkillState(skill.name)
    if player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = state == fk.SwitchYang and "#tj195__juanmou-invoke_yang" or "#tj195__juanmou-invoke_yin",
    }) then
      event:setCostData(self, { choice = state })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local state = event:getCostData(self).choice
    player:drawCards(1, skill.name)
    if player.dead or player:isKongcheng() then return end
    local ids = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = skill.name,
      prompt = state == fk.SwitchYang and "#tj195__juanmou-card_yang" or "#tj195__juanmou-card_yin",
      cancelable = false,
    })
    if #ids == 0 then return end
    if state == fk.SwitchYang then
      room:setCardMark(Fk:getCardById(ids[1]), "@@tj195__juanmou_slash-inhand", 1)
      player:filterHandcards()
    else
      room:recastCard(ids, player, skill.name)
      if player.dead then return end
      local targets = table.filter(room.alive_players, function(p) return not p.chained end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = skill.name,
        prompt = "#tj195__juanmou-choose",
        cancelable = false,
      })
      if #tos > 0 then
        tos[1]:setChainState(true)
      end
    end
  end,
})

skill:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark("@@tj195__juanmou_slash-inhand") ~= 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("fire__slash", card.suit, card.number)
  end,
})

skill:addEffect("targetmod", {
  bypass_times = function(self, player, skill_, scope, card, to)
    return card and card:getMark("@@tj195__juanmou_slash-inhand") ~= 0
  end,
})

skill:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card:getMark("@@tj195__juanmou_slash-inhand") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

skill:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::tj195__juanmou:yang", "tymou_switch:::tj195__juanmou:yin" },
      skill_name = skill.name,
      prompt = "#tymou_switch-choice:::tj195__juanmou",
    })
    setSwitchSkillState(player, skill.name, choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin)
  end,
})

-- AI：总是发动（先摸一张）。阳：把最不值钱的非【杀】/【闪】/【桃】手牌变成火【杀】（没有就最不值钱的）；
-- 阴：重铸最不值钱的手牌，横置一名未横置的敌人（给“绽炎”铺路），没有敌人可选才横置别人（优先自己以外的非队友）。
skill:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
skill:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    if (ai.data[2] or ""):find("card_yang", 1, true) then
      local pick = table.find(cards, function(id)
        return not table.contains({ "slash", "jink", "peach" }, Fk:getCardById(id).trueName)
      end)
      return { pick or cards[1] }, 1
    end
    return { cards[1] }, 1
  end,
})
skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    best = best or table.find(targets, function(p) return not ai:isFriend(p) end) or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return skill
