-- General: tj134__zhoucang (周仓)  Skill: tj134__daopu (刀仆)
-- original (blade effect re-implemented after freekill-core standard_cards/pkg/skills/blade.lua, GPL-3.0)
local tj134__daopu = fk.CreateSkill{
  name = "tj134__daopu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj134__daopu"] = "刀仆",
  [":tj134__daopu"] = "锁定技，若你的装备区没有武器牌，你视为装备着【青龙偃月刀】；若你的装备有武器牌，你视为拥有【青龙偃月刀】的攻击特效；当你装备着【青龙偃月刀】时，你即将造成的伤害翻倍。当转换的【杀】结算完成进入弃牌堆时，你可以从弃牌堆获得一张【杀】并使用之。",

  ["#tj134__daopu-blade"] = "刀仆：你可以对 %src 再使用一张【杀】（青龙偃月刀）",
  ["#tj134__daopu-invoke"] = "刀仆：你可以从弃牌堆获得一张【杀】并使用之",
  ["#tj134__daopu-get"] = "刀仆：选择要获得的【杀】",
  ["#tj134__daopu-use"] = "刀仆：请使用这张【杀】",
}

-- true when the player counts as "equipped with Blade": a real one, or the virtual one (no weapon equipped)
local function hasBlade(player)
  local weapons = player:getEquipments(Card.SubtypeWeapon)
  if #weapons == 0 then return true end
  return table.find(weapons, function(id)
    local c = player:getVirtualEquip(id) or Fk:getCardById(id)
    return c.name == "blade"
  end) ~= nil
end

-- true when the Blade effect has to be supplied by this skill (i.e. the real Blade skill is not already there)
local function needBladeEffect(player)
  return not table.find(player:getEquipments(Card.SubtypeWeapon), function(id)
    local c = player:getVirtualEquip(id) or Fk:getCardById(id)
    return c.name == "blade"
  end)
end

-- virtual Blade: attack range 3 while no weapon is equipped
tj134__daopu:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    if player:hasSkill(tj134__daopu.name) and #player:getEquipments(Card.SubtypeWeapon) == 0 then
      return 3
    end
  end,
})

-- Blade's effect: after your Slash is cancelled out by a Jink you may use another Slash on the same target
tj134__daopu:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj134__daopu.name) and data.from == player and data.card.trueName == "slash" and
      data.to and not data.to.dead and needBladeEffect(player)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseCard(player, {
      skill_name = "slash",
      pattern = "slash",
      prompt = "#tj134__daopu-blade:" .. data.to.id,
      cancelable = true,
      extra_data = {
        must_targets = {data.to.id},
        exclusive_targets = {data.to.id},
        bypass_distances = true,
        bypass_times = true,
      }
    })
    if use then
      use.extraUse = true
      event:setCostData(self, {extra_data = use})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local use = event:getCostData(self).extra_data
    if player.dead or table.find(use.tos, function(p) return p.dead end) then return end
    player.room:useCard(use)
  end,
})

-- while equipped with Blade (real or virtual), damage you are about to deal is doubled
tj134__daopu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj134__daopu.name) and hasBlade(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(data.damage)
  end,
})

-- a converted Slash enters the discard pile after its use is settled
tj134__daopu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(tj134__daopu.name) then return false end
    local room = player.room
    local ok = false
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonUse and #move.moveInfo > 0 then
        ok = true
        break
      end
    end
    if not ok then return false end
    local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if e == nil then return false end
    local use = e.data
    if use.card.trueName ~= "slash" or not use.card:isVirtual() or #use.card.subcards == 0 then return false end
    return table.find(room.discard_pile, function(id)
      return Fk:getCardById(id).trueName == "slash"
    end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj134__daopu.name,
      prompt = "#tj134__daopu-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slashes = table.filter(room.discard_pile, function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    if #slashes == 0 then return end
    local id = slashes[1]
    if #slashes > 1 then
      local chosen = room:askToChooseCards(player, {
        target = player,
        min = 1,
        max = 1,
        flag = { card_data = { { tj134__daopu.name, slashes } } },
        skill_name = tj134__daopu.name,
        prompt = "#tj134__daopu-get",
      })
      if chosen and #chosen > 0 and table.contains(slashes, chosen[1]) then
        id = chosen[1]
      end
    end
    room:obtainCard(player, id, true, fk.ReasonJustMove, player, tj134__daopu.name)
    if player.dead or not table.contains(player:getCardIds("h"), id) then return end
    room:askToUseRealCard(player, {
      pattern = {id},
      skill_name = tj134__daopu.name,
      prompt = "#tj134__daopu-use",
      cancelable = false,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

return tj134__daopu
