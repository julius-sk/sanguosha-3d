-- General: tj198__weisunshangxiang (威孙尚香)  Skill: tj198__saran (飒然)
-- adapted from tenyear/pkg/tenyear_wei/skills/saran.lua (GPL-3.0); the equip effect is rewritten for this rule text
local skill = fk.CreateSkill {
  name = "tj198__saran",
}

Fk:loadTranslationTable{
  ["tj198__saran"] = "飒然",
  [":tj198__saran"] = "你出牌阶段使用【杀】的次数+X（X为你装备区内牌的数量）。当你造成或受到1点伤害后，你恢复一个装备栏并将牌堆顶的一张牌视为该副类别的随机一张装备牌置于其中。",

  ["#tj198__saran-choice"] = "飒然：请选择要恢复的装备栏（牌堆顶牌将视为对应的随机装备置入其中）",
}

local all_slots = { "WeaponSlot", "ArmorSlot", "DefensiveRideSlot", "OffensiveRideSlot", "TreasureSlot" }

---@param player ServerPlayer
local function sealedEquipSlots(player)
  local ret = {}
  for _, slot in ipairs(all_slots) do
    if table.contains(player.sealedSlots, slot) then
      table.insert(ret, slot)
    end
  end
  return ret
end

local spec = {
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and #sealedEquipSlots(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = sealedEquipSlots(player)
    if #choices == 0 then return end
    local choice = choices[1]
    if #choices > 1 then
      choice = room:askToChoice(player, {
        choices = choices,
        skill_name = skill.name,
        prompt = "#tj198__saran-choice",
      })
    end
    room:resumePlayerArea(player, { choice })
    if player.dead then return end
    local subtype = Util.convertSubtypeAndEquipSlot(choice)
    local names = table.filter(Fk:getAllCardNames("e"), function(name)
      return Fk:cloneCard(name).sub_type == subtype
    end)
    if #names == 0 then return end
    local id = room:getNCards(1)[1]
    if not id then return end
    local card = Fk:cloneCard(room:tableRandomPick(names))
    card:addSubcard(id)
    card.skillName = skill.name
    room:moveCardIntoEquip(player, card, skill.name, true, player)
  end,
}

skill:addEffect(fk.Damage, {
  anim_type = "offensive",
  trigger_times = spec.trigger_times,
  can_trigger = spec.can_trigger,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = spec.trigger_times,
  can_trigger = spec.can_trigger,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect("targetmod", {
  residue_func = function(self, player, skill_, scope)
    if skill_.trueName == "slash_skill" and player:hasSkill(skill.name) and scope == Player.HistoryPhase then
      return #player:getCardIds("e")
    end
  end,
})

return skill
