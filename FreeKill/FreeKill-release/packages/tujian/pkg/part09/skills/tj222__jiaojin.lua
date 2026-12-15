-- General: 界孙鲁班 (tj222__jiesunluban) / Skill: 骄矜
-- adapted from tenyear/pkg/tenyear_ex/skills/jiaojin.lua (follow-up effect is original)
local jiaojin = fk.CreateSkill {
  name = "tj222__jiaojin",
}

Fk:loadTranslationTable{
  ["tj222__jiaojin"] = "骄矜",
  [":tj222__jiaojin"] = "当你成为其他角色使用【杀】或普通锦囊牌的目标后，你可以弃置一张装备牌或失去一点体力，令此牌对你无效，然后你可以令一名男性角色选择是否对你选择的另一名其他角色使用一张手牌。若其：①使用手牌，你摸两张牌；②未使用手牌或未造成伤害，你可以令其失去1点体力，此技能本回合失效。",

  ["#tj222__jiaojin-invoke"] = "骄矜：是否令 %dest 使用的%arg对你无效（需弃置一张装备牌或失去1点体力）？",
  ["tj222__jiaojin_discard"] = "弃置一张装备牌",
  ["tj222__jiaojin_losehp"] = "失去1点体力",
  ["#tj222__jiaojin-discard"] = "骄矜：弃置一张装备牌",
  ["#tj222__jiaojin-male"] = "骄矜：你可以选择一名男性角色，令其选择是否对你指定的另一名角色使用一张手牌",
  ["#tj222__jiaojin-victim"] = "骄矜：选择 %dest 使用手牌的目标角色",
  ["#tj222__jiaojin-use"] = "骄矜：你可以对 %dest 使用一张手牌（%src 发动）",
  ["#tj222__jiaojin-lose"] = "骄矜：是否令 %dest 失去1点体力？",
}

jiaojin:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaojin.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      data.from ~= player
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "tj222__jiaojin_discard", "tj222__jiaojin_losehp", "Cancel" }
    local choices = table.simpleClone(all_choices)
    if not table.find(player:getCardIds("he"), function(id)
      return Fk:getCardById(id).type == Card.TypeEquip and not player:prohibitDiscard(id)
    end) then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = jiaojin.name,
      prompt = "#tj222__jiaojin-invoke::" .. data.from.id .. ":" .. data.card:toLogString(),
    })
    if choice == "tj222__jiaojin_discard" then
      local cards = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = jiaojin.name,
        cancelable = true,
        pattern = ".|.|.|.|.|equip",
        prompt = "#tj222__jiaojin-discard",
        skip = true,
      })
      if #cards > 0 then
        event:setCostData(self, {cards = cards})
        return true
      end
    elseif choice == "tj222__jiaojin_losehp" then
      event:setCostData(self, {cards = {}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    if #cards > 0 then
      room:throwCard(cards, jiaojin.name, player, player)
    else
      room:loseHp(player, 1, jiaojin.name)
    end
    data:setNullified(player)
    if player.dead then return end
    local males = table.filter(room.alive_players, function(p)
      return p:isMale() and #room:getOtherPlayers(p, false) > (p == player and 0 or 1)
    end)
    if #males == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = males,
      min_num = 1,
      max_num = 1,
      prompt = "#tj222__jiaojin-male",
      skill_name = jiaojin.name,
      cancelable = true,
    })
    if #tos == 0 then return end
    local male = tos[1]
    local victims = table.filter(room.alive_players, function(p)
      return p ~= player and p ~= male
    end)
    if #victims == 0 then return end
    tos = room:askToChoosePlayers(player, {
      targets = victims,
      min_num = 1,
      max_num = 1,
      prompt = "#tj222__jiaojin-victim::" .. male.id,
      skill_name = jiaojin.name,
      cancelable = false,
    })
    if #tos == 0 then return end
    local victim = tos[1]
    local use
    if not male:isKongcheng() then
      use = room:askToUseRealCard(male, {
        pattern = male:getCardIds("h"),
        skill_name = jiaojin.name,
        prompt = "#tj222__jiaojin-use:" .. player.id .. ":" .. victim.id,
        cancelable = true,
        extra_data = {
          exclusive_targets = { victim.id },
          bypass_distances = true,
          bypass_times = true,
        },
      })
    end
    if player.dead then return end
    if use then
      player:drawCards(2, jiaojin.name)
    end
    if not use or not use.damageDealt then
      if not male.dead and not player.dead and room:askToSkillInvoke(player, {
        skill_name = jiaojin.name,
        prompt = "#tj222__jiaojin-lose::" .. male.id,
      }) then
        room:loseHp(male, 1, jiaojin.name)
      end
      if not player.dead then
        room:invalidateSkill(player, jiaojin.name, "-turn")
      end
    end
  end,
})

-- AI: nullify harmful cards from enemies. Pay with a cheap equip when possible; pay 1 hp only at hp >= 3
-- (the follow-up usually costs a male enemy 1 hp or draws me two, so it roughly pays back).
jiaojin:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e or ai:isFriend(e.data.from) then return { "Cancel" }, 0 end
    local c = e.data.card
    if not (c.is_damage_card or table.contains({ "dismantlement", "snatch" }, c.trueName)) then
      return { "Cancel" }, 0
    end
    if table.contains(choices, "tj222__jiaojin_discard") then return { "tj222__jiaojin_discard" }, 1 end
    if player.hp >= 3 and not (e.data.card.trueName == "slash" and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)) then
      return { "tj222__jiaojin_losehp" }, 1
    end
    return { "Cancel" }, 0
  end,
})
jiaojin:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    -- equips still in hand are the cheapest to give up
    local inhand = table.find(cards, function(id) return table.contains(ai.player:getCardIds("h"), id) end)
    return { inhand or cards[1] }, 1
  end,
})
-- male: a friend (with cards) attacks an enemy and I draw two; otherwise a male enemy, who then loses 1 hp.
-- victim: an enemy (lowest hp); if the male is an enemy, preferably his own teammate so he holds back.
jiaojin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj222__jiaojin-male") then
      local friend, enemy
      for _, p in ipairs(targets) do
        if p ~= ai.player and ai:isFriend(p) and p:getHandcardNum() >= 2 then friend = p end
        if ai:isEnemy(p) then enemy = p end
      end
      local pick = friend or enemy
      return pick and { pick } or {}, 1
    end
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    return { best or targets[1] }, 1
  end,
})
jiaojin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local id = tonumber(parts[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to and ai:isEnemy(to) or false
  end,
})

return jiaojin
