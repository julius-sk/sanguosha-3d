-- General: tj028__mouwangyi (谋王异)  Skill: 贞烈
-- ①改编自 OL 界王异〖贞烈〗(packages/ol/pkg/ol_exyj/skills/zhenlie.lua, GPL-3.0)；②③为牌面新增

local zhenlie = fk.CreateSkill {
  name = "tj028__zhenlie",
}

Fk:loadTranslationTable{
  ["tj028__zhenlie"] = "贞烈",
  [":tj028__zhenlie"] = "①当你成为其他角色使用【杀】或普通锦囊牌的目标时，你可以失去1点体力令此牌对你无效，然后你可以选择一项："..
  "1.获得使用者一张牌；2.于本回合结束阶段发动一次〖秘计〗。②每回合限一次，当其他角色使用即时牌指定自己为唯一目标时，"..
  "你可以失去1点体力令此牌额外结算一次。③你受到非卡牌造成的伤害时，你可以弃置至多伤害量张牌然后弃置伤害来源等量张牌并对其造成等量伤害。",

  ["#tj028__zhenlie-invoke"] = "贞烈：是否失去1点体力，令 %src 使用的%arg对你无效？",
  ["#tj028__zhenlie-extra"] = "贞烈：是否失去1点体力，令 %src 对自己使用的%arg额外结算一次？",
  ["#tj028__zhenlie-discard"] = "贞烈：你可以弃置至多 %arg 张牌，然后弃置 %src 等量张牌并对其造成等量伤害",
  ["tj028__zhenlie_prey"] = "获得%dest一张牌",
  ["tj028__zhenlie_miji"] = "于本回合结束阶段发动一次〖秘计〗",
  ["@@tj028__zhenlie-turn"] = "贞烈",
}

-- ① 成为目标时（TargetConfirming）
zhenlie:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhenlie.name) and data.from ~= player and
      (data.card:isCommonTrick() or data.card.trueName == "slash")
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhenlie.name,
      prompt = "#tj028__zhenlie-invoke:" .. data.from.id .. "::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, zhenlie.name)
    data:setNullified(player)
    if player.dead then return end
    local from = data.from
    local all_choices = { "tj028__zhenlie_prey::" .. from.id, "tj028__zhenlie_miji", "Cancel" }
    local choices = { "Cancel" }
    if player:hasSkill("tj028__miji", true) then
      table.insert(choices, 1, all_choices[2])
    end
    if not from.dead and not from:isNude() then
      table.insert(choices, 1, all_choices[1])
    end
    if #choices == 1 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = zhenlie.name,
    })
    if choice:startsWith("tj028__zhenlie_prey") then
      local id = room:askToChooseCard(player, {
        target = from,
        flag = "he",
        skill_name = zhenlie.name,
      })
      room:obtainCard(player, id, false, fk.ReasonPrey, player, zhenlie.name)
    elseif choice == "tj028__zhenlie_miji" then
      -- 多次选择此项也只多发动一次（牌面「发动一次」）
      room:setPlayerMark(player, "@@tj028__zhenlie-turn", 1)
    end
  end,
})

-- ② 其他角色使用即时牌（基本牌或普通锦囊牌）指定其自己为唯一目标时
zhenlie:addEffect(fk.TargetSpecifying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(zhenlie.name) and data.to == target and
      #data.use.tos == 1 and (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      player:getMark("tj028__zhenlie_extra-turn") == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhenlie.name,
      prompt = "#tj028__zhenlie-extra:" .. target.id .. "::" .. data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj028__zhenlie_extra-turn", 1)
    room:loseHp(player, 1, zhenlie.name)
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

-- ③ 受到非卡牌造成的伤害时
zhenlie:addEffect(fk.DamageInflicted, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhenlie.name) and not data.card and
      data.from and data.from ~= player and not data.from.dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = data.damage,
      include_equip = true,
      skill_name = zhenlie.name,
      cancelable = true,
      prompt = "#tj028__zhenlie-discard:" .. data.from.id .. "::" .. data.damage,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { data.from }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local cards = event:getCostData(self).cards
    local n = #cards
    room:throwCard(cards, zhenlie.name, player, player)
    if player.dead or from.dead then return end
    if not from:isNude() then
      local ids = from:getCardIds("he")
      if #ids > n then
        ids = room:askToChooseCards(player, {
          target = from,
          min = n,
          max = n,
          flag = "he",
          skill_name = zhenlie.name,
        })
      end
      room:throwCard(ids, zhenlie.name, from, player)
    end
    if not from.dead then
      room:damage{
        from = player,
        to = from,
        damage = n,
        skillName = zhenlie.name,
      }
    end
  end,
})

-- AI ①：失去1点体力换「此牌无效+拿使用者一张牌/秘计」，只对敌人的伤害牌、且体力≥3时用；
--   有【闪】的【杀】、【铁索连环】之类不值得。
-- AI ②：只在队友体力≤1 时对其自用的【桃】加一次结算，且自己体力≥3。
-- AI ③：对敌人的非卡牌伤害，弃至多伤害量张最不值钱的牌，弃其等量牌并反伤。
local harmful = { duel = true, fire_attack = true, snatch = true, dismantlement = true,
  savage_assault = true, archery_attack = true }
zhenlie:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local use_event = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not use_event then return false end
    local use = use_event.data
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj028__zhenlie-extra") then
      return player.hp >= 3 and use.card.trueName == "peach" and ai:isFriend(use.from) and use.from.hp <= 1
    end
    if player.hp < 3 or not use.from or not ai:isEnemy(use.from) then return false end
    local name = use.card.trueName
    if name == "slash" then
      return not table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
    end
    if name == "savage_assault" then
      return not table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end)
    end
    if name == "archery_attack" then
      return not table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
    end
    return harmful[name] == true
  end,
})

-- 选项：已损失体力≥2 时要秘计（摸得多），否则拿使用者一张牌
zhenlie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj028__zhenlie_miji") and ai.player:getLostHp() >= 2 then
      return { "tj028__zhenlie_miji" }, 1
    end
    for _, c in ipairs(choices) do
      if c:startsWith("tj028__zhenlie_prey") then return { c }, 1 end
    end
    return { choices[1] }, 1
  end,
})

zhenlie:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local from = parts[2] and ai.room:getPlayerById(tonumber(parts[2]))
    if not (from and ai:isEnemy(from)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, math.min(data.num, #cards) + 1), 1
  end,
})

return zhenlie
