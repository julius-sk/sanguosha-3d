-- General: 全琮 (tj224__quancong) / Skill: 邀名 (tj224__yaoming)
-- original。读法（见 status.json notes）：①选“你”或“其”中的一人，弃置该角色场上（装备区或判定区）的一张牌，
-- 该角色下次造成伤害时 +1；②选“你”或“其”中的一人，其从牌堆随机使用一张装备牌，然后你本轮不能再对其发动〖邀名〗。
local yaoming = fk.CreateSkill{
  name = "tj224__yaoming",
}

Fk:loadTranslationTable{
  ["tj224__yaoming"] = "邀名",
  [":tj224__yaoming"] = "一名角色失去最后的手牌后，你可以摸一张牌，令其摸一张牌且你选择一项：①弃置你/其场上的一张牌然后你/其下次造成伤害时伤害+1；②令你或其从牌堆随机使用一张装备牌，然后你本轮不能再对其发动“邀名”。",

  ["#tj224__yaoming-invoke"] = "邀名：%dest 失去了最后的手牌，你可以与其各摸一张牌并选择一项",
  ["#tj224__yaoming-choice"] = "邀名：选择一项（%dest）",
  ["tj224__yaoming_disc_self"] = "弃置你场上一张牌，你下次造成的伤害+1",
  ["tj224__yaoming_disc_other"] = "弃置其场上一张牌，其下次造成的伤害+1",
  ["tj224__yaoming_equip_self"] = "你从牌堆随机使用一张装备牌",
  ["tj224__yaoming_equip_other"] = "其从牌堆随机使用一张装备牌",
  ["@tj224__yaoming_dmg"] = "邀名+",
  ["#tj224__yaoming_dmg_log"] = "%from 受〖邀名〗影响，造成的伤害+%arg",
}

local function emptied(player, data)
  -- 返回本次移动后变成没有手牌的角色（失去最后的手牌）
  local ret = {}
  for _, move in ipairs(data) do
    if move.from and move.from:isKongcheng() and not move.from.dead then
      for _, info in ipairs(move.moveInfo) do
        if info.fromArea == Card.PlayerHand then
          table.insertIfNeed(ret, move.from)
          break
        end
      end
    end
  end
  return ret
end

yaoming:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(yaoming.name) then return false end
    local ban = player:getTableMark("tj224__yaoming_ban-round")
    return table.find(emptied(player, data), function(p) return not table.contains(ban, p.id) end) ~= nil
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local targets = emptied(player, data)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not player:hasSkill(yaoming.name) then break end
      if not p.dead and not table.contains(player:getTableMark("tj224__yaoming_ban-round"), p.id) then
        event:setCostData(self, { tos = { p } })
        self:doCost(event, nil, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local p = event:getCostData(self).tos[1]
    return player.room:askToSkillInvoke(player, {
      skill_name = yaoming.name,
      prompt = "#tj224__yaoming-invoke::" .. p.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    player:drawCards(1, yaoming.name)
    if not to.dead then to:drawCards(1, yaoming.name) end
    if player.dead then return end
    local all = { "tj224__yaoming_disc_self", "tj224__yaoming_disc_other", "tj224__yaoming_equip_self", "tj224__yaoming_equip_other" }
    local choices = {}
    local function hasField(p)
      return not p.dead and #p:getCardIds("ej") > 0
    end
    if hasField(player) then table.insert(choices, all[1]) end
    if to ~= player and hasField(to) then table.insert(choices, all[2]) end
    table.insert(choices, all[3])
    if to ~= player and not to.dead then table.insert(choices, all[4]) end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all,
      skill_name = yaoming.name,
      prompt = "#tj224__yaoming-choice::" .. to.id,
    })
    local who = (choice:endsWith("self")) and player or to
    if choice:startsWith("tj224__yaoming_disc") then
      local id = room:askToChooseCard(player, {
        target = who,
        flag = "ej",
        skill_name = yaoming.name,
      })
      room:throwCard(id, yaoming.name, who, player)
      if not who.dead then
        room:addPlayerMark(who, "@tj224__yaoming_dmg", 1)
      end
    else
      if not who.dead then
        local ids = table.filter(room.draw_pile, function(id)
          local c = Fk:getCardById(id)
          return c.type == Card.TypeEquip and who:canUseTo(c, who)
        end)
        if #ids > 0 then
          room:useCard{ from = who, tos = { who }, card = Fk:getCardById(table.random(ids)) }
        end
      end
      room:addTableMarkIfNeed(player, "tj224__yaoming_ban-round", to.id)
    end
  end,
})

-- “下次造成伤害时伤害+1”：与技能拥有者无关，标记在谁身上就对谁生效
yaoming:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj224__yaoming_dmg") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = player:getMark("@tj224__yaoming_dmg")
    player.room:setPlayerMark(player, "@tj224__yaoming_dmg", 0)
    player.room:sendLog{ type = "#tj224__yaoming_dmg_log", from = player.id, arg = n }
    data:changeDamage(n)
  end,
})

-- AI：
--   * 发动：对象是友方（含自己）就发动；是敌人时（会让其摸一张）只在自己有空装备栏、能选「你使用装备」时发动。
--   * 选项：判定区有牌的友方优先弃其场上的牌（随机弃一张场上牌，可能弃到判定牌）；
--     否则给有空装备栏的友方（先自己）从牌堆用装备；绝不弃敌人场上的牌（会让其下次伤害 +1）。
local EQUIP_SUBTYPES = { Card.SubtypeWeapon, Card.SubtypeArmor, Card.SubtypeDefensiveRide,
  Card.SubtypeOffensiveRide, Card.SubtypeTreasure }
local function emptySlots(p)
  return #table.filter(EQUIP_SUBTYPES, function(t) return p:hasEmptyEquipSlot(t) end)
end

yaoming:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    if not to then return false end
    if ai:isFriend(to) then return true end
    return emptySlots(ai.player) > 0
  end,
})

yaoming:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local id = tonumber((ai.data[6] or ""):split(":")[3])
    local to = id and ai.room:getPlayerById(id) or player
    local function pick(c) return table.contains(choices, c) and c end
    local friendTo = to ~= player and ai:isFriend(to)
    local choice = (#player:getCardIds("j") > 0 and pick("tj224__yaoming_disc_self"))
      or (friendTo and #to:getCardIds("j") > 0 and pick("tj224__yaoming_disc_other"))
      or (emptySlots(player) > 0 and pick("tj224__yaoming_equip_self"))
      or (friendTo and emptySlots(to) > 0 and pick("tj224__yaoming_equip_other"))
      or pick("tj224__yaoming_equip_self")
      or choices[1]
    return { choice }, 1
  end,
})

return yaoming
