-- General: tj141__xingxiahouba (星夏侯霸)  Skill: 维谷
-- adapted from tenyear/pkg/tenyear_star/skills/weigu.lua (FreeKill community package, GPL-3.0)


local tj141__weigu = fk.CreateSkill {
  name = "tj141__weigu",
}

Fk:loadTranslationTable{
  ["tj141__weigu"] = "维谷",
  [":tj141__weigu"] = "你使用伤害牌指定唯一目标或成为伤害牌的唯一目标时，你可以弃置一张可指定自己为目标的牌，然后选择一项：1.移动场上一张牌；2.令你攻击范围内的所有角色也成为此牌目标（不包括此牌使用者）。此牌结算后若此牌未造成伤害，你失去1点体力并摸两张牌。",

  ["#tj141__weigu-invoke"] = "维谷：你可以弃置一张可指定自己为目标的牌，选择一项",
  ["#tj141__weigu-choice"] = "维谷：请选择执行一项",
  ["tj141__weigu_damage"] = "对一名角色造成2点伤害",
  ["tj141__weigu_move"] = "移动场上一张牌",
  ["tj141__weigu_add"] = "令攻击范围内所有角色成为此牌目标",

}

tj141__weigu:addAuxActiveSkill("tj141__weigu_active", {
  interaction = function (self, player)
    local choices = { "tj141__weigu_add" }
    if player:getMark("@@tj141__juefa") > 0 then
      table.insert(choices, 1, "tj141__weigu_damage")
    else
      table.insert(choices, 1, "tj141__weigu_move")
    end
    return UI.ComboBox { choices = choices }
  end,
  card_num = 0,
  min_target_num = 0,
  max_target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "tj141__weigu_damage" then
      return #selected == 0
    elseif self.interaction.data == "tj141__weigu_move" then
      if #selected == 0 then
        return #to_select:getCardIds("ej") > 0
      elseif #selected == 1 then
        return table.find(selected[1]:getCardIds("ej"), function (id)
          return selected[1]:canMoveCardInBoardTo(to_select, id)
        end)
      end
    elseif self.interaction.data == "tj141__weigu_add" then
      return false
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data == "tj141__weigu_damage" then
      return #selected == 1
    elseif self.interaction.data == "tj141__weigu_move" then
      return #selected == 2
    elseif self.interaction.data == "tj141__weigu_add" then
      return #selected == 0
    end
  end,
})

---@type TrigSkelSpec<AimFunc>
local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("he"), function (id)
      local card = Fk:getCardById(id)
      if table.contains(card:getAvailableTargets(player, { bypass_times = true }), player) then
        return true
      elseif card.trueName == "peach" then  --FIXME: 直接特判了
        return not player:isProhibited(player, card)
      end
    end)
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj141__weigu.name,
      cancelable = true,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#tj141__weigu-invoke",
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj141__weigu.name, player, player)
    if player.dead then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj141__weigu_active",
      prompt = "#tj141__weigu-choice",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      dat.interaction = "tj141__weigu_add"
    end
    if dat.interaction == "tj141__weigu_damage" then
      room:damage{
        from = player,
        to = dat.targets[1],
        damage = 2,
        skillName = tj141__weigu.name,
      }
    elseif dat.interaction == "tj141__weigu_move" then
      room:askToMoveCardInBoard(player, {
        target_one = dat.targets[1],
        target_two = dat.targets[2],
        skill_name = tj141__weigu.name,
      })
    elseif dat.interaction == "tj141__weigu_add" then
      local tos = table.filter(data:getExtraTargets({ bypass_distances = true }), function(p)
        return p ~= data.from and player:inMyAttackRange(p)
      end)
      if #tos > 0 then
        room:doIndicate(player, tos)
        data:addTarget(tos)
      end
    end
    data.extra_data = data.extra_data or {}
    data.extra_data.tj141__weigu = data.extra_data.tj141__weigu or {}
    table.insertIfNeed(data.extra_data.tj141__weigu, player)
  end,
}

tj141__weigu:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj141__weigu.name) and
      data:isOnlyTarget(data.to) and data.card.is_damage_card and
      not player:isNude()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj141__weigu:addEffect(fk.TargetConfirming, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj141__weigu.name) and
      data:isOnlyTarget(player) and data.card.is_damage_card and
      not player:isNude()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj141__weigu:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and data.extra_data and table.contains(data.extra_data.tj141__weigu or {}, player) and
      not data.damageDealt
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, tj141__weigu.name, player)
    if not player.dead then
      player:drawCards(2, tj141__weigu.name)
    end
  end,
})

-- 方案：绝伐期间对体力最低的敌人造成 2 点伤害；否则把敌人装备移到缺该槽的友方 / 友方判定区的牌移给敌人；
-- 否则若攻击范围内（不含使用者）全是敌人，令他们也成为目标。没有好方案就不发动。
local function weiguPlan(ai)
  if ai.mem.tj141_weigu ~= nil then return ai.mem.tj141_weigu end
  local player, room = ai.player, ai.room
  local plan = false
  if player:getMark("@@tj141__juefa") > 0 then
    local best
    for _, p in ipairs(room.alive_players) do
      if ai:isEnemy(p) and (best == nil or p.hp + p.shield < best.hp + best.shield) then best = p end
    end
    if best then plan = { {}, { best }, "tj141__weigu_damage" } end
  else
    for _, a in ipairs(room.alive_players) do
      for _, b in ipairs(room.alive_players) do
        if not plan and a ~= b then
          local good = (ai:isEnemy(a) and ai:isFriend(b) and table.find(a:getCardIds("e"), function(id)
            return a:canMoveCardInBoardTo(b, id)
          end)) or (ai:isFriend(a) and ai:isEnemy(b) and table.find(a:getCardIds("j"), function(id)
            return a:canMoveCardInBoardTo(b, id)
          end))
          if good then plan = { {}, { a, b }, "tj141__weigu_move" } end
        end
      end
    end
    if not plan then
      local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      local from = e and e.data.from
      local adds = table.filter(room.alive_players, function(p)
        return p ~= from and p ~= player and player:inMyAttackRange(p)
      end)
      if #adds > 0 and table.every(adds, function(p) return ai:isEnemy(p) end) then
        plan = { {}, {}, "tj141__weigu_add" }
      end
    end
  end
  ai.mem.tj141_weigu = plan
  return plan
end
-- 发动（弃一张能指定自己的牌）：有方案、体力 >= 2 才发动，弃最便宜的一张（尽量不弃桃）
tj141__weigu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    if ai.player.hp < 2 or not weiguPlan(ai) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local pick = table.find(cards, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if not pick then return {}, 0 end
    return { pick }, 1
  end,
})
tj141__weigu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj141__weigu_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    ai.mem.tj141_weigu = nil
    local plan = weiguPlan(ai)
    if not plan then
      -- 不可取消：退而求其次
      local spec = Fk.skills["tj141__weigu_active"]:interaction(ai.player)
      if table.contains(spec.choices or {}, "tj141__weigu_damage") then
        for _, p in ipairs(ai.room.alive_players) do
          if ai:isEnemy(p) then return { {}, { p }, "tj141__weigu_damage" }, 1 end
        end
      end
      return { {}, {}, "tj141__weigu_add" }, 1
    end
    return plan, 1
  end,
})

return tj141__weigu
