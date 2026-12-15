-- General: 谋董承 (tj326__moudongcheng) / Skill: 斗围 (tj326__douwei)
-- adapted from tenyear/pkg/tenyear_mou/skills/douwei.lua (FreeKill community package, GPL-3.0)
local tj326__douwei = fk.CreateSkill{
  name = "tj326__douwei",
}

Fk:loadTranslationTable{
  ["tj326__douwei"] = "斗围",
  [":tj326__douwei"] = "出牌阶段，你可以重铸一张伤害牌，并视为对任意名攻击范围内包含你的其他角色使用之，若有其他角色因此进入濒死状态，你回复1点体力并恢复1个装备栏，然后此技能本回合失效。",

  ["#tj326__douwei"] = "斗围：重铸一张伤害牌，视为对任意名攻击范围内包含你的角色使用之",
  ["#tj326__douwei-resume"] = "斗围：恢复一个装备栏",

}

tj326__douwei:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj326__douwei",
  card_num = 1,
  min_target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).is_damage_card
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player and to_select:inMyAttackRange(player)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local name = Fk:getCardById(effect.cards[1]).name
    room:recastCard(effect.cards, player, tj326__douwei.name)
    if player.dead then return end
    local targets = table.simpleClone(effect.tos)
    targets = table.filter(targets, function(p)
      return not p.dead
    end)
    if #targets == 0 then return end
    room:sortByAction(targets)
    room:useVirtualCard(name, nil, player, targets, tj326__douwei.name, true)
  end,
})

tj326__douwei:addEffect(fk.EnterDying, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj326__douwei.name) and target ~= player and
      data.damage and data.damage.card and player.room.logic:damageByCardEffect() and
      table.contains(data.damage.card.skillNames, tj326__douwei.name) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        return use.card == data.damage.card and use.from == player and not player.dead
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:invalidateSkill(player, tj326__douwei.name, "-turn")
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj326__douwei.name,
      }
    end
    if not player.dead then
      local slots = table.filter(player.sealedSlots, function (slot)
        return slot ~= Player.JudgeSlot
      end)
      if #slots > 0 then
        local choice = room:askToChoice(player, {
          choices = slots,
          skill_name = tj326__douwei.name,
          prompt = "#tj326__douwei-resume",
        })
        room:resumePlayerArea(player, choice)
      end
    end
  end,
})

-- 出牌：重铸（等于换一张）一张伤害牌，对攻击范围内含自己的所有敌人视为使用；挑推演收益最高的牌
tj326__douwei:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local tos = table.filter(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and p:inMyAttackRange(player)
    end)
    if #tos == 0 then return nil, 0 end
    local best, best_val, seen = nil, 0, {}
    for _, id in ipairs(ai:getEnabledCards()) do
      local name = Fk:getCardById(id).name
      if not seen[name] then
        seen[name] = true
        local card = Fk:cloneCard(name)
        card.skillName = self.skill_name
        local targets = table.filter(tos, function(p) return not player:isProhibited(p, card) end)
        if #targets > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = targets, card = card }
          end)
          if v > best_val then best, best_val = { { id }, targets }, v end
        end
      end
    end
    return best, best_val
  end,
})

return tj326__douwei
