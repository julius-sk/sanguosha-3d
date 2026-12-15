-- General: 谋乐进 (tj019__moulejin)
-- Skill: 协御 (tj019__xieyu)
-- original

local xieyu = fk.CreateSkill{
  name = "tj019__xieyu",
}

Fk:loadTranslationTable{
  ["tj019__xieyu"] = "协御",
  [":tj019__xieyu"] = "每回合限一次，一名角色受到伤害后，若你与其距离不大于2，你可以废除自己的一个装备栏并令“骁果”本回合失效，然后其选择一项：1.获得一点护甲；2.复原武将牌并摸两张牌。",

  ["#tj019__xieyu-invoke"] = "协御：你可以废除自己的一个装备栏并令“骁果”本回合失效，令 %dest 获得护甲或复原并摸牌",
  ["#tj019__xieyu-choice"] = "协御：请选择一项",
  ["tj019__xieyu_shield"] = "获得1点护甲",
  ["tj019__xieyu_reset"] = "复原武将牌并摸两张牌",
}

xieyu:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xieyu.name) and not target.dead and
      player:usedSkillTimes(xieyu.name, Player.HistoryTurn) == 0 and
      (target == player or player:distanceTo(target) <= 2) and
      #player:getAvailableEquipSlots() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local slots = player:getAvailableEquipSlots()
    local choices = {}
    for _, s in ipairs(slots) do
      table.insertIfNeed(choices, s)
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = xieyu.name,
      prompt = "#tj019__xieyu-invoke::"..target.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:abortPlayerArea(player, { event:getCostData(self).choice })
    if not player.dead then
      room:invalidateSkill(player, "tj019__xiaoguo", "-turn", xieyu.name)
    end
    if target.dead then return end
    local choice = room:askToChoice(target, {
      choices = { "tj019__xieyu_shield", "tj019__xieyu_reset" },
      skill_name = xieyu.name,
      prompt = "#tj019__xieyu-choice",
    })
    if choice == "tj019__xieyu_shield" then
      room:changeShield(target, 1)
    else
      target:reset()
      if not target.dead then
        target:drawCards(2, xieyu.name)
      end
    end
  end,
})

-- AI：废装备栏是永久代价（还让骁果本回合失效），只在队友（含自己）体力≤2 或背面朝上时发动，
-- 优先废空着的、不重要的栏（宝物→进攻马→防御马→防具→武器）。
-- 受益者：背面朝上就复原并摸牌；否则体力≤2 要护甲，手牌≤1 要摸牌，其余要护甲。
local slot_order = { "TreasureSlot", "OffensiveRideSlot", "DefensiveRideSlot", "ArmorSlot", "WeaponSlot" }
local slot_subtype = {
  TreasureSlot = Card.SubtypeTreasure, OffensiveRideSlot = Card.SubtypeOffensiveRide,
  DefensiveRideSlot = Card.SubtypeDefensiveRide, ArmorSlot = Card.SubtypeArmor, WeaponSlot = Card.SubtypeWeapon,
}
xieyu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    if table.contains(choices, "tj019__xieyu_shield") then
      if not player.faceup then return { "tj019__xieyu_reset" }, 1 end
      if player.hp > 2 and player:getHandcardNum() <= 1 then return { "tj019__xieyu_reset" }, 1 end
      return { "tj019__xieyu_shield" }, 1
    end
    local parts = (ai.data[6] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if not (to and ai:isFriend(to) and (to.hp <= 2 or not to.faceup)) then return { "Cancel" }, 0 end
    local pick
    for _, empty in ipairs({ true, false }) do
      for _, s in ipairs(slot_order) do
        if not pick and table.contains(choices, s) and
          ((player:getEquipment(slot_subtype[s]) == nil) == empty) then
          pick = s
        end
      end
    end
    return { pick or "Cancel" }, 1
  end,
})

return xieyu
