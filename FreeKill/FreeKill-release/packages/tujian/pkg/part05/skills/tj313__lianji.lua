-- General: tj313__zuwangyun (族王允)  Skill: 连计
-- 改编自手杀 王允〖连计〗(packages/mobile/pkg/mobile_sp/skills/lianji.lua, GPL-3.0)
-- 与官方的区别：时机改为准备阶段 / 第偶数次受到伤害后；两名角色都必须是其他角色；
-- 前者造成伤害后你可以获得那张武器牌（官方是攒标记）。【七宝刀】用 gamemode 包的 seven_stars_sword（文字与网站专属牌一致）。

local lianji = fk.CreateSkill {
  name = "tj313__lianji",
}

Fk:loadTranslationTable{
  ["tj313__lianji"] = "连计",
  [":tj313__lianji"] = "准备阶段或当你受到偶数次伤害时，你可以选择两名其他角色，令前者随机使用牌堆中的一张武器牌"..
  "（优先使用【青釭剑】并将之替换为【七宝刀】），然后前者视为对后者随机使用一张【杀】或伤害类锦囊牌，若其造成伤害你可以获得此武器牌。",

  ["#tj313__lianji-choose"] = "连计：你可以依次选择两名其他角色，前者随机使用一张武器牌，然后视为对后者随机使用一张伤害牌",
  ["#tj313__lianji-prey"] = "连计：是否获得%arg？",
}

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 2,
      max_num = 2,
      skill_name = lianji.name,
      prompt = "#tj313__lianji-choose",
      cancelable = true,
    })
    if #tos == 2 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos
    local user, to = tos[1], tos[2]
    local weapon
    local cards = table.filter(room.draw_pile, function(id)
      return Fk:getCardById(id).sub_type == Card.SubtypeWeapon and user:canUseTo(Fk:getCardById(id), user)
    end)
    if #cards > 0 then
      local qg = table.find(cards, function(id) return Fk:getCardById(id).name == "qinggang_sword" end)
      local card = Fk:getCardById(qg or room:tableRandomPick(cards))
      if qg and Fk.all_card_types["seven_stars_sword"] then
        room:moveCardTo(card, Card.Void, nil, fk.ReasonJustMove, lianji.name)
        card = room:printCard("seven_stars_sword", Card.Spade, 6)
      end
      if user:canUseTo(card, user) then
        weapon = card.id
        room:useCard{
          from = user,
          tos = { user },
          card = card,
        }
      end
    end
    if user.dead or to.dead then return end
    local names = table.filter({ "slash", "duel", "fire_attack", "savage_assault", "archery_attack" }, function(name)
      local card = Fk:cloneCard(name)
      card.skillName = lianji.name
      return user:canUseTo(card, to, { bypass_distances = true, bypass_times = true })
    end)
    if #names == 0 then return end
    local use = room:useVirtualCard(room:tableRandomPick(names), nil, user, to, lianji.name, true)
    if use and use.damageDealt and not player.dead and weapon and
      table.contains({ Card.PlayerEquip, Card.PlayerHand, Card.DiscardPile, Card.DrawPile }, room:getCardArea(weapon)) and
      room:getCardOwner(weapon) ~= player then
      if room:askToSkillInvoke(player, {
        skill_name = lianji.name,
        prompt = "#tj313__lianji-prey:::" .. Fk:getCardById(weapon):toLogString(),
      }) then
        room:obtainCard(player, weapon, true, fk.ReasonPrey, player, lianji.name)
      end
    end
  end,
}

lianji:addEffect(fk.EventPhaseStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianji.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 1
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- 受到伤害的次数整局累计；第 2、4、6…次受到伤害后可以发动
lianji:addEffect(fk.Damaged, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianji.name) and player:getMark("tj313__lianji_count") % 2 == 0 and
      #player.room:getOtherPlayers(player, false) > 1
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianji.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj313__lianji_count", 1)
  end,
})

-- AI：前者（拿武器、出伤害牌的人）优先选友方，后者选体力最低的敌人；没有友方时让两名敌人互打
lianji:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local friends, enemies = {}, {}
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then table.insert(friends, p) elseif ai:isEnemy(p) then table.insert(enemies, p) end
    end
    if #enemies == 0 then return {}, 0 end
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    local victim = enemies[1]
    local user = friends[1] or enemies[2]
    if not user then return {}, 0 end
    return { user, victim }, 1
  end,
})

-- 获得武器：不抢友方已装备的那把
lianji:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local log = ai.data[2]:split(":")[4]
    for _, p in ipairs(ai.room.alive_players) do
      if p ~= ai.player and ai:isFriend(p) then
        for _, id in ipairs(p:getEquipments(Card.SubtypeWeapon)) do
          if Fk:getCardById(id):toLogString() == log then return false end
        end
      end
    end
    return true
  end,
})

return lianji
