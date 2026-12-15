-- General: tj105__moumachao (谋马超)  Skill: 迅驰
-- 原创技能（无官方对应）。七种坐骑的「驰骋」效果按网站武将数据「马超·驰骋」那张技能牌的文字（用户 2026-12-12 裁定）。
-- 驰骋：把手牌里的这张坐骑牌置入自己的宝物栏。坐骑不是宝物，所以照「戎甲」的做法包在空白装备 treasure__tj_blank 里放进去；
--       宝物栏原有的牌被替换（进弃牌堆）；宝物栏被废除时不能驰骋。放进宝物栏的坐骑没有距离效果。
-- 用户 2026-12-12 裁定：只要场上有存活的〖迅驰〗拥有者，任何角色都能驰骋自己手牌里的坐骑并发动其效果；
-- 摸牌（坐骑进出装备区）和回合结束获得坐骑仍只属于〖迅驰〗拥有者。
-- 实现：七个驰骋效果的 can_trigger 不检查 player 是否拥有本技能，只检查「场上有迅驰拥有者」＋「player 手里有这张坐骑」。

local xunchi = fk.CreateSkill {
  name = "tj105__xunchi",
  tags = { Skill.Compulsory },
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["tj105__xunchi"] = "迅驰",
  [":tj105__xunchi"] = "锁定技，坐骑牌进入或离开装备区时，你摸一张牌。你的回合结束时，你获得一张坐骑牌。所有的坐骑牌拥有各自的“驰骋”效果。"..
  "（驰骋：将此坐骑牌从手牌区置于宝物牌区）"..
  "<br><b>赤兔</b>：当你使用伤害牌的所有结算完成后，你可以“驰骋”，然后直到本回合结束或有角色死亡，红色伤害牌造成的伤害+1。"..
  "<br><b>的卢</b>：当你于回合外因非使用失去牌的所有结算完成后，你可以“驰骋”，然后摸两倍于你失去数量的牌并进入“调离”状态直至本回合结束。"..
  "<br><b>绝影</b>：当你受到其他角色的致命伤害时，你可以“驰骋”，然后将伤害来源所有基本牌替换为【影】并减少至多等量伤害。"..
  "<br><b>爪黄飞电</b>：一名其他角色于其回合内使用复数张【杀】时，你可以“驰骋”，然后取消之并令其随机弃置等量张牌且令其进行一次【闪电】判定。"..
  "<br><b>骅骝</b>：当其他角色使用【酒】【杀】造成伤害后，你可以“驰骋”，然后你获得进入弃牌堆的【酒】，并令其翻面。"..
  "<br><b>紫骍</b>：当其他角色因非用【桃】的方式回复体力时，你可以“驰骋”，然后令此次回复无效，其下次受到伤害后失去等量体力。"..
  "<br><b>大宛</b>：当其他角色于伤害结算中发动非锁定技时，你可以“驰骋”然后失去一半的体力（向上取整）并摸等量的牌，令此技能无效直至本回合结束。",

  ["#tj105__xunchi-chicheng"] = "迅驰：是否「驰骋」%arg（置入宝物栏）并发动其效果？",
  ["#tj105__xunchi-chicheng-to"] = "迅驰：是否「驰骋」%arg（置入宝物栏），对 %dest 发动其效果？",
  ["@@tj105__chitu-turn"] = "赤兔",
  ["@tj105__zixing"] = "紫骍",
}

local function isMount(id)
  local sub = Fk:getCardById(id).sub_type
  return sub == Card.SubtypeOffensiveRide or sub == Card.SubtypeDefensiveRide
end

---@param player Player
---@param name string
---@return integer?
local function horseInHand(player, name)
  return table.find(player:getCardIds("h"), function(id)
    return Fk:getCardById(id).name == name
  end)
end

---@param player ServerPlayer
---@param name string
local function canChicheng(player, name)
  if player.dead or horseInHand(player, name) == nil then return false end
  return table.find(player.room.alive_players, function(p) return p:hasSkill(xunchi.name) end) ~= nil and
    #player:getAvailableEquipSlots(Card.SubtypeTreasure) > 0
end

--- 执行「驰骋」，成功置入宝物栏返回 true
---@param player ServerPlayer
---@param name string
local function chicheng(player, name)
  local room = player.room
  local id = horseInHand(player, name)
  if not id then return false end
  local card = Fk:cloneCard("treasure__tj_blank")
  card:addSubcard(id)
  room:moveCardIntoEquip(player, card, xunchi.name, true, player)
  return room:getCardArea(id) == Card.PlayerEquip and room:getCardOwner(id) == player
end

---@param player ServerPlayer
---@param name string
---@param to? ServerPlayer
local function ask(player, name, to)
  return player.room:askToSkillInvoke(player, {
    skill_name = xunchi.name,
    prompt = to and ("#tj105__xunchi-chicheng-to::" .. to.id .. ":" .. name) or ("#tj105__xunchi-chicheng:::" .. name),
  })
end

-- 坐骑牌进入或离开装备区：每张摸一张
xunchi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(xunchi.name) then return false end
    local n = 0
    for _, move in ipairs(data) do
      for _, info in ipairs(move.moveInfo) do
        if isMount(info.cardId) and (info.fromArea == Card.PlayerEquip or move.toArea == Card.PlayerEquip) then
          n = n + 1
        end
      end
    end
    if n > 0 then
      event:setCostData(self, { n = n })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(event:getCostData(self).n, xunchi.name)
  end,
})

-- 回合结束时：获得一张坐骑牌（先找牌堆，再找弃牌堆）
xunchi:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xunchi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(room.draw_pile, isMount)
    if #ids == 0 then ids = table.filter(room.discard_pile, isMount) end
    if #ids > 0 then
      room:obtainCard(player, room:tableRandomPick(ids), true, fk.ReasonJustMove, player, xunchi.name)
    end
  end,
})

-- 赤兔
xunchi:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.is_damage_card and canChicheng(player, "chitu")
  end,
  on_cost = function(self, event, target, player, data)
    return ask(player, "chitu")
  end,
  on_use = function(self, event, target, player, data)
    if chicheng(player, "chitu") then
      player.room:setPlayerMark(player, "@@tj105__chitu-turn", 1)
    end
  end,
})
xunchi:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@@tj105__chitu-turn") > 0 and data.card and data.card.is_damage_card and
      data.card.color == Card.Red
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})
xunchi:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@@tj105__chitu-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj105__chitu-turn", 0)
  end,
})

-- 的卢
xunchi:addEffect(fk.AfterCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if player.room.current == player or not canChicheng(player, "dilu") then return false end
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason ~= fk.ReasonUse and
        not (move.to == player and (move.toArea == Card.PlayerEquip or move.toArea == Card.PlayerHand)) then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            n = n + 1
          end
        end
      end
    end
    if n > 0 then
      event:setCostData(self, { n = n })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    return ask(player, "dilu")
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).n
    if chicheng(player, "dilu") then
      player:drawCards(2 * n, xunchi.name)
      if not player.dead then
        -- 调离：与【调虎离山】相同的状态（pkg/cards 的 tj__lure_tiger）
        room:setPlayerMark(player, "@@tj_lure_tiger-turn", 1)
        room:setPlayerMark(player, MarkEnum.PlayerRemoved .. "-turn", 1)
      end
    end
  end,
})

-- 绝影
xunchi:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.from and data.from ~= player and
      data.damage >= player.hp + player.shield and canChicheng(player, "jueying")
  end,
  on_cost = function(self, event, target, player, data)
    if ask(player, "jueying", data.from) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if not chicheng(player, "jueying") then return end
    local basics = table.filter(from:getCardIds("h"), function(id)
      return Fk:getCardById(id).type == Card.TypeBasic
    end)
    if #basics == 0 then return end
    room:moveCardTo(basics, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, xunchi.name, nil, true, player)
    if not from.dead and Fk.all_card_types["shade"] then
      room:moveCardTo(U.getShade(room, #basics), Card.PlayerHand, from, fk.ReasonJustMove, xunchi.name, nil, true, player)
    end
    data:changeDamage(-math.min(#basics, data.damage))
  end,
})

-- 爪黄飞电
local function slashCount(room, p)
  return #room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
    return e.data.from == p and e.data.card.trueName == "slash"
  end, Player.HistoryTurn)
end
xunchi:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and data.card.trueName == "slash" and player.room.current == target and
      canChicheng(player, "zhuahuangfeidian") and slashCount(player.room, target) >= 2
  end,
  on_cost = function(self, event, target, player, data)
    if ask(player, "zhuahuangfeidian", target) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not chicheng(player, "zhuahuangfeidian") then return end
    local n = slashCount(room, target)
    data:removeAllTargets()
    if target.dead then return end
    local cards = table.filter(target:getCardIds("he"), function(id)
      return not target:prohibitDiscard(id)
    end)
    if #cards > 0 then
      room:throwCard(table.random(cards, n), xunchi.name, target, target)
    end
    if target.dead then return end
    local judge = { who = target, reason = "lightning", pattern = ".|2~9|spade" }
    room:judge(judge)
    if judge:matchPattern() and not target.dead then
      room:damage{
        to = target,
        damage = 3,
        damageType = fk.ThunderDamage,
        skillName = xunchi.name,
      }
    end
  end,
})

-- 骅骝
xunchi:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (target and target ~= player and not target.dead and data.card and data.card.trueName == "slash" and
      canChicheng(player, "hualiu")) then return false end
    local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    return use ~= nil and use.data.card == data.card and use.data.extra_data ~= nil and
      (use.data.extra_data.drankBuff or 0) > 0
  end,
  on_cost = function(self, event, target, player, data)
    if ask(player, "hualiu", target) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not chicheng(player, "hualiu") then return end
    -- 该角色本回合使用过、现在在弃牌堆里的【酒】
    local ids = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      if e.data.from == target and e.data.card.trueName == "analeptic" then
        for _, id in ipairs(Card:getIdList(e.data.card)) do
          if room:getCardArea(id) == Card.DiscardPile then table.insertIfNeed(ids, id) end
        end
      end
      return false
    end, Player.HistoryTurn)
    if #ids > 0 and not player.dead then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, xunchi.name)
    end
    if not target.dead then
      target:turnOver()
    end
  end,
})

-- 紫骍
xunchi:addEffect(fk.PreHpRecover, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and not (data.card and data.card.trueName == "peach") and data.num > 0 and
      canChicheng(player, "zixing")
  end,
  on_cost = function(self, event, target, player, data)
    if ask(player, "zixing", target) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not chicheng(player, "zixing") then return end
    local n = data.num
    data:preventRecover()
    room:addPlayerMark(target, "@tj105__zixing", n)
  end,
})
xunchi:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj105__zixing") > 0 and not player.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@tj105__zixing")
    room:setPlayerMark(player, "@tj105__zixing", 0)
    room:loseHp(player, n, xunchi.name)
  end,
})

-- 大宛
xunchi:addEffect(fk.SkillEffect, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (target and target ~= player and canChicheng(player, "dayuan")) then return false end
    local skill = data.skill
    if not skill or skill:isInstanceOf(CardSkill) or skill:hasTag(Skill.Compulsory) then return false end
    local skel = skill:getSkeleton()
    if not skel or skel.attached_equip or skel.name:endsWith("&") or not target:hasSkill(skel.name, true) then return false end
    return player.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    if ask(player, "dayuan", target) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not chicheng(player, "dayuan") then return end
    local n = (player.hp + 1) // 2
    if n > 0 then
      room:loseHp(player, n, xunchi.name)
      if not player.dead then
        player:drawCards(n, xunchi.name)
      end
    end
    if not target.dead then
      room:invalidateSkill(target, data.skill:getSkeleton().name, "-turn")
    end
  end,
})

-- AI（锁定技里的「驰骋」询问）：自用的效果总是发动；对他人的效果只对敌人发动；大宛要失去一半体力，体力≥3才用
xunchi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local name = parts[4]
    local to = parts[3] ~= "" and ai.room:getPlayerById(tonumber(parts[3])) or nil
    if name == "chitu" or name == "dilu" or name == "jueying" then return true end
    if not (to and ai:isEnemy(to)) then return false end
    if name == "dayuan" then return ai.player.hp >= 3 end
    return true
  end,
})

return xunchi
