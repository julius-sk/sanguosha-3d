-- General: tj005__jiezhangliao (界张辽)  Skill: tj005__dengfeng (登锋)
-- adapted from mobile/pkg/mobile_mougong/skills/dengfeng.lua (GPL-3.0), extended for this rule text
local skill = fk.CreateSkill {
  name = "tj005__dengfeng",
}

Fk:loadTranslationTable{
  ["tj005__dengfeng"] = "登锋",
  [":tj005__dengfeng"] = "准备阶段或当你受到伤害后， 你可以选择一名角色并选择一项： ①选择其装备区里Y张牌，令其获得之，你本回合前Y次对其使用牌可以额外结算一次； ②你从牌堆中获得一张【杀】，此杀不计次数且此【杀】造成伤害后你摸一张牌； ③背水：翻面。",

  ["#tj005__dengfeng-choose"] = "登锋：你可以选择一名角色，令其收回装备牌，或你获得一张【杀】",
  ["tj005__dengfeng_equip"] = "选择其装备区里任意张牌令其收回，本回合前等量次对其使用牌可额外结算一次",
  ["tj005__dengfeng_slash"] = "你从牌堆中获得一张不计次数的【杀】，此【杀】造成伤害后你摸一张牌",
  ["tj005__dengfeng_beishui"] = "背水：翻面",
  ["#tj005__dengfeng-cards"] = "登锋：选择 %dest 装备区里的任意张牌，令其获得之",
  ["#tj005__dengfeng-extra"] = "登锋：是否令%arg对 %dest 额外结算一次？",
  ["@@tj005__dengfeng-inhand"] = "登锋",
}

local function extraMark(player)
  return "tj005__dengfeng_" .. player.id .. "-turn"
end

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj005__dengfeng-choose",
      skill_name = skill.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local all_choices = { "tj005__dengfeng_equip", "tj005__dengfeng_slash", "tj005__dengfeng_beishui" }
    local choices = { "tj005__dengfeng_slash" }
    if #to:getCardIds("e") > 0 then
      choices = all_choices
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = skill.name,
    })
    if choice ~= "tj005__dengfeng_slash" and not to.dead and #to:getCardIds("e") > 0 then
      local cards = room:askToChooseCards(player, {
        target = to,
        min = 1,
        max = #to:getCardIds("e"),
        flag = "e",
        skill_name = skill.name,
        prompt = "#tj005__dengfeng-cards::" .. to.id,
      })
      if #cards > 0 then
        room:obtainCard(to, cards, true, fk.ReasonPrey, to, skill.name)
        if not to.dead and not player.dead then
          room:addPlayerMark(to, extraMark(player), #cards)
        end
      end
    end
    if choice ~= "tj005__dengfeng_equip" and not player.dead then
      local ids = room:getCardsFromPileByRule("slash")
      if #ids > 0 then
        room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, skill.name, nil, true, player,
          "@@tj005__dengfeng-inhand")
      end
    end
    if choice == "tj005__dengfeng_beishui" and not player.dead then
      player:turnOver()
    end
  end,
}

skill:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and target == player and player.phase == Player.Start
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and target == player
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- Option 1: the first Y cards used on that player this turn may take effect once more.
skill:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.card.type ~= Card.TypeEquip and
      data.card.sub_type ~= Card.SubtypeDelayedTrick and
      table.find(data.tos, function(p) return p:getMark(extraMark(player)) > 0 end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(data.tos) do
      if p:getMark(extraMark(player)) > 0 then
        room:removePlayerMark(p, extraMark(player), 1)
        if room:askToSkillInvoke(player, {
          skill_name = skill.name,
          prompt = "#tj005__dengfeng-extra::" .. p.id .. ":" .. data.card:toLogString(),
        }) then
          data:changeEffectTimes(p, 1)
        end
      end
    end
  end,
})

-- Option 2: the gained slash is not counted, and draws a card when it deals damage.
skill:addEffect("targetmod", {
  bypass_times = function(self, player, skill_, scope, card)
    return card and card:getMark("@@tj005__dengfeng-inhand") > 0
  end,
})

skill:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card:getMark("@@tj005__dengfeng-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    data.extra_data = data.extra_data or {}
    data.extra_data.tj005__dengfeng = player.id
  end,
})

skill:addEffect(fk.Damage, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and data.card then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        return use.card == data.card and use.extra_data and use.extra_data.tj005__dengfeng == player.id
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, skill.name)
  end,
})

-- AI: an enemy with equipment (take it back into hand, extra resolutions on them) when I have cards to
-- follow up; otherwise just fetch the uncounted slash (target myself). Back-water only while face down.
local function dengfengPlan(ai)
  local player = ai.player
  if player:getHandcardNum() >= 2 then
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isEnemy(p) and #p:getCardIds("e") > 0 then return p, true end
    end
  end
  return player, false
end
skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local to = dengfengPlan(ai)
    return { to }, 1
  end,
})
skill:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if not ai.player.faceup and table.contains(choices, "tj005__dengfeng_beishui") then
      return { "tj005__dengfeng_beishui" }, 1
    end
    -- same state as when the target was picked, so the plan repeats
    local _, equip = dengfengPlan(ai)
    if equip and table.contains(choices, "tj005__dengfeng_equip") then
      return { "tj005__dengfeng_equip" }, 1
    end
    return { "tj005__dengfeng_slash" }, 1
  end,
})
-- extra resolution on the marked player: yes when it is an enemy
skill:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return skill
