-- General: 凌操 (tj240__lingcao) / Skill: 独锋
-- adapted from tenyear/pkg/tenyear_huicui/skills/dufeng.lua
local dufeng = fk.CreateSkill {
  name = "tj240__dufeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["tj240__dufeng"] = "独锋",
  [":tj240__dufeng"] = "锁定技，出牌阶段开始时，你选择至少一项：1.失去1点体力；2.废除一个装备栏。然后你摸X张牌，且你本阶段攻击范围与使用【杀】的次数上限均改为X（X为你已废除的装备栏数加已损失的体力值，至多为你的体力上限）。你每造成一点伤害获得一个阴阳鱼。",

  ["tj240__dufeng_abort"] = "废除一个装备栏",
  ["#tj240__dufeng-abort"] = "独锋：请选择一个装备栏废除",

}

dufeng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and target:hasSkill(dufeng.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choiceList = { "loseHp" }
    if #player:getAvailableEquipSlots() > 0 then
      table.insert(choiceList, "tj240__dufeng_abort")
    end

    local choices = room:askToChoices(player, {
      choices = choiceList,
      min_num = 1,
      max_num = 2,
      skill_name = dufeng.name,
      all_choices = { "loseHp", "tj240__dufeng_abort" },
      cancelable = false,
    })

    local toAbort
    if table.contains(choices, "tj240__dufeng_abort") then
      toAbort = room:askToChoice(player, {
        choices = player:getAvailableEquipSlots(),
        skill_name = dufeng.name,
        prompt = "#tj240__dufeng-abort",
      })
    end

    if table.contains(choices, "loseHp") then
      room:loseHp(player, 1, dufeng.name)
      if player.dead then return end
    end
    if toAbort then
      room:abortPlayerArea(player, toAbort)
      if player.dead then return end
    end

    local num = math.min(player:getLostHp() + #player.sealedSlots, player.maxHp)
    if num > 0 then
      room:setPlayerMark(player, "tj240__dufeng_buff-phase", num)
      player:drawCards(num, dufeng.name)
    end
  end,
})

dufeng:addEffect("atkrange", {
  fixed_func = function(self, from)
    if from:getMark("tj240__dufeng_buff-phase") > 0 then
      return from:getMark("tj240__dufeng_buff-phase")
    end
  end,
})

dufeng:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and player:getMark("tj240__dufeng_buff-phase") > 0 and scope == Player.HistoryPhase then
      return player:getMark("tj240__dufeng_buff-phase") - 1
    end
  end,
})

-- AI: lose hp while healthy (hp >= 3); abolish a slot when low on hp or when an empty low-value slot is free.
-- Slot to abolish: empty slots first, in order treasure > +1 horse > weapon > -1 horse > armor.
local SLOT_ORDER = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.WeaponSlot, Player.DefensiveRideSlot, Player.ArmorSlot }
local function isSlotEmpty(player, slot)
  return #player:getEquipments(Util.convertSubtypeAndEquipSlot(slot)) == 0
end
dufeng:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if table.contains(choices, "loseHp") then
      local ret = {}
      local can_abort = table.contains(choices, "tj240__dufeng_abort")
      local cheap = can_abort and table.find({ Player.TreasureSlot, Player.OffensiveRideSlot }, function(s)
        return table.contains(player:getAvailableEquipSlots(), s) and isSlotEmpty(player, s)
      end)
      if player.hp >= 3 or not can_abort then table.insert(ret, "loseHp") end
      if can_abort and (player.hp < 3 or cheap) then table.insert(ret, "tj240__dufeng_abort") end
      return ret, 1
    end
    -- which slot to abolish
    for _, empty in ipairs({ true, false }) do
      for _, s in ipairs(SLOT_ORDER) do
        if table.contains(choices, s) and isSlotEmpty(player, s) == empty then return { s }, 1 end
      end
    end
    return { choices[1] }, 0
  end,
})

-- 你每造成一点伤害获得一个阴阳鱼（用 part02 的通用阴阳鱼：出牌阶段弃一枚摸一张；弃牌阶段开始时弃一枚手牌上限+2）
dufeng:addEffect(fk.Damage, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dufeng.name) and data.damage > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj02__yinyangfish", data.damage)
    if not player:hasSkill("tj02__yinyangfish&", true) then
      room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
    end
  end,
})

return dufeng
