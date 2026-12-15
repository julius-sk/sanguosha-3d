-- General: 孙鸢 (tj379__sunyuan) / Skill: 飒影 (tj379__saying)
-- adapted from ol/pkg/xinghe/skills/tongxin.lua（第 2 项）和 tenyear/pkg/tenyear_test/skills/zaozen.lua、zaozen_active.lua（第 1 项）(GPL-3.0)
--
-- 取舍：
--   * 第 1 项没写时机，照十周年王笙「遭谮」做成当前回合角色出牌阶段可用的主动技（其他角色通过分发的
--     技能 tj379__saying& 发动，孙鸢自己的回合直接发动本技能），【杀】的目标由弃牌的角色选（不能选孙鸢）。
--     当前回合角色就是孙鸢时，「对当前回合角色使用两张【杀】」无法执行，跳过。
--   * 「每回合各限一次」= 第 1 项、第 2 项每回合各一次（第 2 项的造成 / 受到伤害合计一次）。
--   * 第 2 项「至多 X+1 张」= 1 到 X+1 张，由你选。
local tj379__saying = fk.CreateSkill{
  name = "tj379__saying",
  attached_skill_name = "tj379__saying&",
}

Fk:loadTranslationTable{
  ["tj379__saying"] = "飒影",
  [":tj379__saying"] = "每回合各限一次，1.当前回合角色可弃置一张非基本牌，然后令你视为对一名其他角色使用一张【杀】，若此【杀】造成伤害，本回合你视为所有【杀】的使用者；若此【杀】未造成伤害，你视为对当前回合角色依次使用两张【杀】。2.当你造成或受到伤害后，你可弃置受伤角色至多X+1张牌对伤害来源造成一点伤害（X为受伤角色已损失体力值），然后你获得弃置的牌中的【杀】且你使用这些【杀】无次数限制。",

  ["#tj379__saying-invoke"] = "飒影：你可以弃置 %dest 至多%arg张牌，对 %src 造成1点伤害",
  ["@@tj379__saying-inhand"] = "飒影",
  ["@@tj379__saying-turn"] = "飒影",
  ["#tj379__saying-self"] = "飒影：弃置一张非基本牌，视为对一名其他角色使用【杀】",

}

---@type TrigSkelSpec<DamageTrigFunc>
local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj379__saying.name) and data.from and
      player:getMark("tj379__saying2-turn") == 0 and
      #data.to:getCardIds("he") > 0 and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj379__saying.name,
      prompt = "#tj379__saying-invoke:"..data.from.id..":"..data.to.id..":"..(data.to:getLostHp() + 1),
    }) then
      event:setCostData(self, {tos = { data.to }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj379__saying2-turn", 1)
    local n = data.to:getLostHp() + 1
    local cards = room:askToChooseCards(player, {
      min = 1,
      max = n,
      target = data.to,
      flag = "he",
      skill_name = tj379__saying.name,
    })
    room:throwCard(cards, tj379__saying.name, data.to, player)
    if data.from and not data.from.dead then
      room:damage{
        from = player,
        to = data.from,
        damage = 1,
        skillName = tj379__saying.name,
      }
    end
    if player.dead then return end
    cards = table.filter(cards, function (id)
      return Fk:getCardById(id).trueName == "slash" and table.contains(room.discard_pile, id)
    end)
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tj379__saying.name, nil, true, player, "@@tj379__saying-inhand")
    end
  end,
}

tj379__saying:addEffect(fk.Damage, spec)
tj379__saying:addEffect(fk.Damaged, spec)

-- 第 1 项：孙鸢自己是当前回合角色时
tj379__saying:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj379__saying-self",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:getMark("tj379__saying1-turn") == 0 and Fk:currentRoom().current == player
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type ~= Card.TypeBasic and
      not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and
      player:canUseTo(Fk:cloneCard("slash", nil, nil, tj379__saying.name), to_select, { bypass_distances = false, bypass_times = true })
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    room:setPlayerMark(player, "tj379__saying1-turn", 1)
    room:throwCard(effect.cards, tj379__saying.name, player, player)
    if to.dead or player.dead then return end
    local use = room:useVirtualCard("slash", nil, player, to, tj379__saying.name, true)
    if use and use.damageDealt and not player.dead then
      room:setPlayerMark(player, "@@tj379__saying-turn", 1)
    end
  end,
})

-- 本回合你视为所有【杀】的使用者
tj379__saying:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("@@tj379__saying-turn") > 0 and data.card.trueName == "slash" and not player.dead
  end,
  on_refresh = function (self, event, target, player, data)
    data.from = player
  end,
})

tj379__saying:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@tj379__saying-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

tj379__saying:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and card:getMark("@@tj379__saying-inhand") > 0
  end,
})

-- AI ②：prompt 为「来源:受伤者:张数」。只在来源是敌人时发动（要对来源造成 1 点伤害；来源是自己时会伤到自己）。
tj379__saying:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local from = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]) or 0)
    return from ~= nil and from ~= ai.player and ai:isEnemy(from)
  end,
})
-- 弃受伤者的牌：受伤者是敌人时弃满；是自己/友方时只弃【杀】（之后会拿回来），没有【杀】就弃最不值钱的一张。
tj379__saying:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data or {}
    local to = ai.room:getPlayerById(ex.to or 0)
    local all = {}
    for _, area in ipairs(ai.data.data or {}) do table.insertTable(all, area[2]) end
    local min, max = ex.min or 1, ex.max or 1
    if to and ai:isEnemy(to) then return table.slice(all, 1, max + 1), 1 end
    local pick = table.filter(all, function(id) return Fk:getCardById(id).trueName == "slash" end)
    pick = table.slice(pick, 1, max + 1)
    if #pick < min then
      local rest = table.filter(all, function(id) return not table.contains(pick, id) end)
      ai:sortCards(rest, "keep_value")
      for i = 1, min - #pick do table.insert(pick, rest[i]) end
    end
    return pick, 1
  end,
})
-- ①（自己的回合）：弃一张不太值钱的非基本牌，视为对推演收益最高的敌人使用【杀】。
tj379__saying:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local card = Fk:cloneCard("slash")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end) - ai:getCardValue(id, "keep_value") / 10
      if v > best_val then best, best_val = { { id }, { p } }, v end
    end
    return best, best_val
  end,
})

return tj379__saying
