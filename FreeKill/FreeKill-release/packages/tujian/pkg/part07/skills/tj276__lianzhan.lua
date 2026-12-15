-- General: 文丑 (tj276__wenchou) / Skill: 连战 (tj276__lianzhan)
-- adapted from tenyear/pkg/tenyear_star/skills/lianzhan.lua (FreeKill community package, GPL-3.0)
local tj276__lianzhan = fk.CreateSkill {
  name = "tj276__lianzhan",
}

Fk:loadTranslationTable{
  ["tj276__lianzhan"] = "连战",
  [":tj276__lianzhan"] = "当你使用伤害牌指定唯一目标时，你可以选择一项：1.多选择1个目标；2.此牌额外结算一次。然后若你对目标角色造成伤害的次数大于1，你可以回复1点体力（满体力改为摸两张牌）；为0，目标角色视为对你使用同名牌。",

  ["#tj276__lianzhan-choose"] = "连战：你可以令此%arg额外指定目标或额外结算一次",
  ["tj276__lianzhan_target"] = "额外指定一个目标",
  ["tj276__lianzhan_extra"] = "额外结算一次",
  ["#tj276__lianzhan-recover"] = "连战：是否回复1点体力？",
  ["#tj276__lianzhan-draw"] = "连战：是否摸两张牌？",

}

tj276__lianzhan:addAuxActiveSkill("tj276__lianzhan_active", {
  card_num = 0,
  min_target_num = 0,
  max_target_num = 1,
  interaction = function (self, player)
    local all_choices = {"tj276__lianzhan_target", "tj276__lianzhan_extra"}
    local choices = table.simpleClone(all_choices)
    if #self.exclusive_targets == 0 then
      table.remove(choices, 1)
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if self.interaction.data == "tj276__lianzhan_target" then
      return #selected == 0 and table.contains(self.exclusive_targets, to_select.id)
    else
      return false
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if self.interaction.data == "tj276__lianzhan_target" then
      return #selected == 1
    else
      return #selected == 0
    end
  end,
})

tj276__lianzhan:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(tj276__lianzhan.name) and
      data:isOnlyTarget(data.tos[1]) and
      data.card.is_damage_card and
      not table.contains(data.card.skillNames, tj276__lianzhan.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj276__lianzhan_active",
      prompt = "#tj276__lianzhan-choose:::"..data.card:toLogString(),
      extra_data = {
        exclusive_targets = table.map(data:getExtraTargets(), Util.IdMapper),
      }
    })
    if success and dat then
      event:setCostData(self, {tos = dat.targets, choice = dat.interaction})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    if choice == "tj276__lianzhan_target" then
      data:addTarget(event:getCostData(self).tos[1])
    else
      data.additionalEffect = (data.additionalEffect or 0) + 1
    end
    data.extra_data = data.extra_data or {}
    data.extra_data.tj276__lianzhan = player
  end,
})

tj276__lianzhan:addEffect(fk.Damaged, {
  can_refresh = function (self, event, target, player, data)
    if target == player and data.card then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        if use.extra_data and use.extra_data.tj276__lianzhan then
          return table.contains(use.tos, player)
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event then
      local use = use_event.data
      use.extra_data = use.extra_data or {}
      use.extra_data.tj276__lianzhan_count = (use.extra_data.tj276__lianzhan_count or 0) + 1
    end
  end,
})

tj276__lianzhan:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.extra_data and data.extra_data.tj276__lianzhan == player and
      ((data.extra_data.tj276__lianzhan_count or 0) >= 2 or (data.extra_data.tj276__lianzhan_count or 0) == 0)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = data.extra_data.tj276__lianzhan_count
    if n == nil or n == 0 then
      event:setCostData(self, {choice = "negative"})
      return true
    elseif n >= 2 then
      if player:isWounded() then
        if room:askToSkillInvoke(player, {
          skill_name = "tj276__lianzhan",
          prompt = "#tj276__lianzhan-recover"
        }) then
          event:setCostData(self, {choice = "recover"})
          return true
        end
      elseif room:askToSkillInvoke(player, {
        skill_name = "tj276__lianzhan",
        prompt = "#tj276__lianzhan-draw"
      }) then
        event:setCostData(self, {choice = "draw"})
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    player:broadcastSkillInvoke(tj276__lianzhan.name)
    if choice == "recover" then
      if player:isWounded() then
        room:notifySkillInvoked(player, tj276__lianzhan.name, "support")
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = tj276__lianzhan.name,
        }
      end
    elseif choice == "draw" then
      room:notifySkillInvoked(player, tj276__lianzhan.name, "drawcard")
      player:drawCards(2, tj276__lianzhan.name)
    elseif choice == "negative" then
      room:notifySkillInvoked(player, tj276__lianzhan.name, "negative")
      room:sortByAction(data.tos)
      for _, p in ipairs(data.tos) do
        if player.dead then return end
        if not p.dead then
          room:useVirtualCard(data.card.name, nil, p, player, tj276__lianzhan.name, true)
        end
      end
    end
  end,
})

-- AI：只对敌人发动。有可加的敌方目标就多指定一个（选体力最低的），否则令此牌额外结算一次
tj276__lianzhan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj276__lianzhan_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local to = e and e.data.tos[1]
    if not (to and ai:isEnemy(to)) then return nil end
    local best
    for _, pid in ipairs((ai.data[4] or {}).exclusive_targets or {}) do
      local p = ai.room:getPlayerById(pid)
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if best then
      return { {}, { best }, "tj276__lianzhan_target" }, 1
    end
    return { {}, {}, "tj276__lianzhan_extra" }, 1
  end,
})
-- 伤害≥2 次后的回复/摸牌：纯收益
tj276__lianzhan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

return tj276__lianzhan
