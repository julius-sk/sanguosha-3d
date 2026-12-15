-- General: 界典韦 (tj013__jiedianwei) / Skill: 铁卫
-- original
local tiewei = fk.CreateSkill {
  name = "tj013__tiewei",
}

Fk:loadTranslationTable{
  ["tj013__tiewei"] = "铁卫",
  [":tj013__tiewei"] = "每轮开始时，你秘密选择一名角色。每轮限一次，当其受到伤害时，你可以废除一个装备栏然后将伤害转移给你。",
  ["#tj013__tiewei-choose"] = "铁卫：秘密选择一名角色，本轮其受到伤害时你可以废除一个装备栏将伤害转移给你",
  ["#tj013__tiewei-invoke"] = "铁卫：是否废除一个装备栏，将 %dest 受到的%arg点伤害转移给你？",
}

tiewei:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tiewei.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = tiewei.name,
      prompt = "#tj013__tiewei-choose",
      cancelable = false,
      no_indicate = true,
    })
    local to = tos[1] or targets[1]
    -- hidden mark (no "@" prefix): not displayed to anyone
    room:setPlayerMark(player, "tj013__tiewei-round", to.id)
  end,
})

tiewei:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tiewei.name) and target ~= player and
      player:getMark("tj013__tiewei-round") == target.id and
      player:getMark("tj013__tiewei_used-round") == 0 and
      #player:getAvailableEquipSlots() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = player:getAvailableEquipSlots()
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tiewei.name,
      prompt = "#tj013__tiewei-invoke::" .. target.id .. ":" .. data.damage,
    })
    if choice and choice ~= "" and choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj013__tiewei_used-round", 1)
    room:abortPlayerArea(player, { event:getCostData(self).choice })
    if player.dead then return end
    local n = data.damage
    data:preventDamage()
    room:damage{
      from = data.from,
      to = player,
      damage = n,
      damageType = data.damageType,
      card = data.card,
      skillName = data.skillName,
    }
  end,
})

-- 秘密保护：体力最低的友方
tiewei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p.hp < best.hp) then best = p end
    end
    return { best or targets[1] }, 1
  end,
})
-- 转移伤害：友方会因此死亡/濒危，且自己扛得住时；优先废空栏
tiewei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local parts = (ai.data[6] or ""):split(":")
    local to = ai.room:getPlayerById(tonumber(parts[3]) or 0)
    local n = tonumber(parts[4]) or 1
    local me = ai.player
    if not (to and ai:isFriend(to)) or me.hp <= n or (to.hp > n and to.hp + 1 >= me.hp) then
      return { "Cancel" }, 0
    end
    local order = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot, Player.WeaponSlot, Player.ArmorSlot }
    for _, empty in ipairs({ true, false }) do
      for _, slot in ipairs(order) do
        if table.contains(ai.data[1], slot) and
          (#me:getEquipments(Util.convertSubtypeAndEquipSlot(slot)) == 0) == empty then
          return { slot }, 1
        end
      end
    end
    return { "Cancel" }, 0
  end,
})

return tiewei
