
local wdRiceTrigger = fk.CreateTriggerSkill{
  name = "wd_rice_trigger",
  global = true,
  mute = true,
  priority = 0,
  events = {fk.EventPhaseStart},
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Discard and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "wd_rice" end)
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askForUseCard(player, "wd_rice", nil, "#wd_rice-use", true)
    if use then
      self.cost_data = use
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local use = self.cost_data
    player.room:useCard(use)
  end,
}
local wdRiceSkill = fk.CreateActiveSkill{
  name = "wd_rice_skill",
  mod_target_filter = Util.TrueFunc,
  can_use = Util.FalseFunc,
  on_use = function(self, room, use)
    if not use.tos or #TargetGroup:getRealTargets(use.tos) == 0 then
      use.tos = { { use.from } }
    end
  end,
  on_effect = function(self, room, effect)
    local target = room:getPlayerById(effect.to)
    if not target.dead then
      target:drawCards(1, self.name)
      room:addPlayerMark(target, MarkEnum.AddMaxCardsInTurn, 999)
    end
  end
}

local wdGoldTrigger = fk.CreateTriggerSkill{
  name = "wd_gold_trigger",
  global = true,
  mute = true,
  priority = 0,
  events = {fk.DamageInflicted},
  can_trigger = function(self, event, target, player, data)
    return target == player and data.from and data.from ~= player and not data.from.dead and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "wd_gold" end)
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askForUseCard(player, "wd_gold", nil, "#wd_gold-use::"..data.from.id, true)
    if use then
      self.cost_data = use
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local use = self.cost_data
    use.extra_data = use.extra_data or {}
    use.extra_data.wd_gold_to = data.from.id
    use.tos = {{data.from.id}}
    player.room:useCard(use)
    return use.extra_data.wd_gold_effect
  end,
}
local wdGoldSkill = fk.CreateActiveSkill{
  name = "wd_gold_skill",
  can_use = function()
    return false
  end,
  on_effect = function(self, room, effect)
    local target = room:getPlayerById(effect.to)
    if target and not target.dead then
      local cards = room:getSubcardsByRule(effect.card, { Card.Processing })
      if #cards > 0 then
        room:moveCards{
          ids = cards,
          to = target.id,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonGive,
          skillName = self.name,
          proposer = effect.from,
        }
        local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
        if e then
          local use = e.data[1]
          if use.extra_data and use.extra_data.wd_gold_to == effect.to then
            use.extra_data.wd_gold_effect = true
          end
        end
      end
    end
  end
}

local wdLureInDeepTrigger = fk.CreateTriggerSkill{
  name = "wd_lure_in_deep_trigger",
  global = true,
  mute = true,
  priority = 0,
  events = {fk.PreCardEffect},
  can_trigger = function(self, event, target, player, data)
    return data.card.trueName == "slash" and data.to == player.id and
      not (data.unoffsetable or table.contains(data.unoffsetableList or {}, data.to)) and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "wd_lure_in_deep" end)
  end,
  on_cost = function(self, event, target, player, data)
    local prompt = ""
    if data.from then
      prompt = "#wd_lure_in_deep-use:"..data.from.."::"..data.card:toLogString()
    end
    local use = player.room:askForUseCard(player, "wd_lure_in_deep", nil, prompt, true, nil, data)
    if use then
      self.cost_data = use
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local use = self.cost_data
    use.toCard = data.card
    use.responseToEvent = data
    player.room:useCard(use)
    if use.responseToEvent.isCancellOut then
      return true
    end
  end,
}
local wdLureInDeepSkill = fk.CreateActiveSkill{
  name = "wd_lure_in_deep_skill",
  can_use = Util.FalseFunc,
  on_effect = function(self, room, effect)
    if effect.responseToEvent then
      effect.responseToEvent.isCancellOut = true
      local player = room:getPlayerById(effect.from)
      local from = room:getPlayerById(effect.responseToEvent.from)
      if not from or from.dead then return end
      local yes = true
      while not player.dead and not from.dead do
        local use = room:askForUseCard(from, "slash", "slash", "#wd_lure_in_deep-slash:"..player.id, true,
          {must_targets = {player.id}, exclusive_targets = {player.id}, bypass_times = true, bypass_distances = true})
        if not use then break end
        room:useCard(use)
        if use.damageDealt and use.damageDealt[player.id] then
          yes = false
          break
        end
      end
      if yes and not from.dead then
        room:doIndicate(player.id, {from.id})
        room:damage{
          from = player,
          to = from,
          card = effect.card,
          damage = 1,
          skillName = self.name,
        }
      end
    end
  end
}

local wdDrowningSkill = fk.CreateActiveSkill{
  name = "wd_drowning_skill",
  can_use = Util.AoeCanUse,
  on_use = Util.AoeOnUse,
  mod_target_filter = function(self, to_select, selected, user, card, distance_limited)
    return user.id ~= to_select
  end,
  on_effect = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.to)
    if not (effect.extra_data and effect.extra_data.wdDrowning) or target.dead then return end
    if target:hasSkill("#vine_skill") then
      local skill = Fk.skills["#vine_skill"]
      skill:use(fk.PreCardEffect, target, target, effect)
    else
      if target:isNude() then
        room:damage({
          from = player,
          to = target,
          damage = 1,
          card = effect.card,
          skillName = self.name,
        })
      else
        local card = room:askForDiscard(target, 1, 1, true, self.name, true, ".|.|.|.|.|"..effect.extra_data.wdDrowning,
          "#wd_drowning-discard:::"..effect.extra_data.wdDrowning)
        if #card == 0 then
          room:damage({
            from = player,
            to = target,
            damage = 1,
            card = effect.card,
            skillName = self.name,
          })
        end
      end
    end
  end
}
local wdDrowningAction = fk.CreateTriggerSkill{
  name = "wd_drowning_action",
  global = true,
  priority = 0,
  events = {fk.BeforeCardUseEffect},
  can_trigger = function(self, event, target, player, data)
    return data.card.trueName == 'wd_drowning' and (not data.extra_data or not data.extra_data.wdDrowning)
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local from = room:getPlayerById(data.from)
    if not from.dead and not from:isKongcheng() then
      local card = room:askForCard(from, 1, 1, false, "wd_drowning", false, ".", "#wd_drowning-show:::"..data.card:toLogString())
      data.extra_data = data.extra_data or {}
      data.extra_data.wdDrowning = Fk:getCardById(card[1]):getTypeString()
      from:showCards(card)
    end
  end,
}

local wdSaveEnergySkill = fk.CreateActiveSkill{
  name = "wd_save_energy_skill",
  prompt = "#wd_save_energy_skill",
  target_num = 1,
  mod_target_filter = function (self, to_select, selected, player, card, distance_limited, extra_data)
    return to_select ~= player.id
  end,
  target_filter = Util.TargetFilter,
  on_effect = function(self, room, effect)
    local to = room:getPlayerById(effect.to)
    local judge = {
      who = to,
      reason = "wd_save_energy",
      pattern = ".|.|spade,heart,club",
    }
    room:judge(judge)
    local result = judge.card
    if result.suit ~= Card.Diamond then
      to:skip(Player.Discard)
      if not effect.card:isVirtual() or #effect.card.subcards > 0 then
        if effect.card:isVirtual() then
          to:addVirtualEquip(effect.card)
        end
        room:moveCards{
          ids = room:getSubcardsByRule(effect.card, { Card.Processing }),
          to = to.id,
          toArea = Card.PlayerJudge,
          moveReason = fk.ReasonUse
        }
      end
    else
      self:onNullified(room, effect)
    end
  end,
  on_nullified = function(self, room, effect)
    room:moveCards{
      ids = room:getSubcardsByRule(effect.card, { Card.Processing }),
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonUse
    }
  end,
}

local wdSevenStarsSwordSkill = fk.CreateTriggerSkill{
  name = "#wd_seven_stars_sword_skill",
  attached_equip = "wd_seven_stars_sword",
  frequency = Skill.Compulsory,
  events = {fk.TargetSpecified, fk.CardUseFinished},
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(self) and data.card.trueName == "slash" then
      if event == fk.TargetSpecified then
        return data.firstTarget
      else
        return (not data.damageDealt or table.find(TargetGroup:getRealTargets(data.tos), function(id)
          return not data.damageDealt[id] and not player.room:getPlayerById(id).dead end)) and
          player:getEquipment(Card.SubtypeWeapon) ~= nil and
          Fk:getCardById(player:getEquipment(Card.SubtypeWeapon)).name == "wd_seven_stars_sword"
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    if event == fk.TargetSpecified then
      data:setResponseTimes(data:getResponseTimes() + 1)
    else
      local room = player.room
      for _, id in ipairs(TargetGroup:getRealTargets(data.tos)) do
        local p = room:getPlayerById(id)
        if (not data.damageDealt or not data.damageDealt[id]) and not p.dead and player:getEquipment(Card.SubtypeWeapon) then
          room:obtainCard(p, player:getEquipment(Card.SubtypeWeapon), true, fk.ReasonPrey)
          break
        end
      end
    end
  end,
}

local wdSunMoonHalberdSkill = fk.CreateTriggerSkill{
  name = "#wd_sun_moon_halberd_skill",
  attached_equip = "wd_sun_moon_halberd",
  anim_type = "offensive",
  events = {fk.TargetSpecifying},
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self) and data.card.trueName == "slash"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not player:isProhibited(p, data.card) then
        table.insertIfNeed(targets, p.id)
      end
    end
    if #targets == 0 then return end
    local to = room:askForChoosePlayers(player, targets, 1, 1, "#wd_sun_moon_halberd-invoke:::"..data.card:toLogString(), self.name, true)
    if #to > 0 then
      self.cost_data = to[1]
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    TargetGroup:pushTargets(data.targetGroup, self.cost_data)
    local toThrow = table.find(
      player:getEquipments(Card.SubtypeWeapon),
      function(id) return Fk:getCardById(id).name == "wd_sun_moon_halberd" end
    )
    if toThrow then
      room:throwCard({ toThrow }, self.name, player, player)
    end
  end,
}
local wdSunMoonHalberdTrigger = fk.CreateTriggerSkill{
  name = "wd_sun_moon_halberd_trigger",
  mute = true,
  global = true,
  priority = 0, -- game rule
  events = {fk.AfterCardsMove},
  can_trigger = function(self, event, target, player, data)
    if table.find(player:getCardIds("he"), function(id) return Fk:getCardById(id).name == "wd_sun_moon_halberd" end) and
      player:usedSkillTimes(self.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId).name == "wd_sun_moon_halberd" and
              (info.fromArea ~= Card.PlayerEquip or move.moveReason ~= fk.ReasonPutIntoDiscardPile) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId).name == "wd_sun_moon_halberd" and
            (info.fromArea ~= Card.PlayerEquip or move.moveReason ~= fk.ReasonPutIntoDiscardPile) then
            local room = player.room
            if room:getCardArea(info.cardId) == Card.DiscardPile then
              room:delay(1500)
              room:obtainCard(player, info.cardId, true, fk.ReasonPrey)
              return
            end
          end
        end
      end
    end
  end,
}

local wdBreastplateSkill = fk.CreateTriggerSkill{
  name = "#wd_breastplate_skill",
  attached_equip = "wd_breastplate",
  events = {fk.DamageInflicted},
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self) and
    table.find(player:getEquipments(Card.SubtypeArmor), function (id)
      return Fk:getCardById(id).name == "wd_breastplate"
    end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askForSkillInvoke(player, self.name, nil, "#wd_breastplate_skill-invoke")
  end,
  on_use = function(self, event, target, player, data)
    local card = table.find(player:getEquipments(Card.SubtypeArmor), function (id)
      return Fk:getCardById(id).name == "wd_breastplate"
    end)
    if not card then return end
    player.room:throwCard(card, self.name, player, player)
    return true
  end,
}
local wd_breastplate = fk.CreateArmor{
  name = "wd_breastplate",
  suit = Card.Club,
  number = 1,
  equip_skill = wdBreastplateSkill,
  on_uninstall = function(self, room, player)
    if not player.dead and self.equip_skill:isEffectable(player) then
      player:drawCards(1, self.name)
    end
  end,
}