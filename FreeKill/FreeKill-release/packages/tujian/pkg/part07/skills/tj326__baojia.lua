-- General: 谋董承 (tj326__moudongcheng) / Skill: 保驾 (tj326__baojia)
-- adapted from tenyear/pkg/tenyear_mou/skills/baojia.lua (FreeKill community package, GPL-3.0)
local tj326__baojia = fk.CreateSkill{
  name = "tj326__baojia",
}

Fk:loadTranslationTable{
  ["tj326__baojia"] = "保驾",
  [":tj326__baojia"] = "游戏开始时，你可以选择一名其他角色。若如此做，你与其每回合首次受到牌造成的伤害时，你可以废弃1个装备栏并防止此伤害，且此牌结算结束后，你获得之。",

  ["@tj326__baojia"] = "保驾",
  ["#tj326__baojia-choose"] = "保驾：你可以选择一名要保驾的其他角色",
  ["#tj326__baojia-invoke"] = "保驾：是否废除一个装备栏，防止 %dest 受到的伤害？",

}

tj326__baojia:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj326__baojia.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj326__baojia.name,
      prompt = "#tj326__baojia-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, tj326__baojia.name, to.id)
    room:setPlayerMark(player, "@tj326__baojia", to.general)
  end,
})

tj326__baojia:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj326__baojia.name) and
      (target == player or player:getMark(tj326__baojia.name) == target.id) and data.card and
      #player:getAvailableEquipSlots() > 0 and
      #player.room.logic:getEventsOfScope(GameEvent.Damage, 2, function (e)
        local damage = e.data
        return damage.to == target and damage.card ~= nil
      end, Player.HistoryTurn) == 1
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = player:getAvailableEquipSlots()
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj326__baojia.name,
      prompt = "#tj326__baojia-invoke::"..target.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {tos = {target}, choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:abortPlayerArea(player, event:getCostData(self).choice)
    if not player.dead then
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        if use.card == data.card then
          use.extra_data = use.extra_data or {}
          use.extra_data.tj326__baojia = use.extra_data.tj326__baojia or {}
          table.insertIfNeed(use.extra_data.tj326__baojia, player)
        end
      end
    end
  end,
})

tj326__baojia:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.tj326__baojia and table.contains(data.extra_data.tj326__baojia, player) and
      not player.dead and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, tj326__baojia.name, nil, true, player)
  end,
})

-- 游戏开始：保体力最低（同则体力上限最低）的友方
tj326__baojia:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp < best.hp or (p.hp == best.hp and p.maxHp < best.maxHp)) then best = p end
    end
    return best and { best } or {}, 1
  end,
})
-- 防伤：致命/2 点以上，或有空装备栏可废时（体力不高）才废；先废空栏，按宝物>坐骑>武器>防具
tj326__baojia:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local me = ai.player
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]) or 0)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    local n = e and e.data.damage or 1
    if not (to and ai:isFriend(to)) then return { "Cancel" }, 0 end
    local order = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot, Player.WeaponSlot, Player.ArmorSlot }
    local empty = table.find(order, function(slot)
      return table.contains(ai.data[1], slot) and #me:getEquipments(Util.convertSubtypeAndEquipSlot(slot)) == 0
    end)
    if empty and (to.hp <= n + 1 or n >= 2) then return { empty }, 1 end
    if to.hp <= n or n >= 2 then
      local slot = table.find(order, function(s) return table.contains(ai.data[1], s) end)
      if slot then return { slot }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

return tj326__baojia
