-- General: 武诸葛亮 (tj102__wuzhugeliang) / Skill: 情势 (tj102__qingshi)
-- adapted from tenyear/pkg/tenyear_sp/skills/qingshi.lua (FreeKill community package, GPL-3.0)
local tj102__qingshi = fk.CreateSkill {
  name = "tj102__qingshi",
}

Fk:loadTranslationTable{
  ["tj102__qingshi"] = "情势",
  [":tj102__qingshi"] = "每种牌名每回合限一次，当你于出牌阶段内使用一张牌时，若手牌中有同名牌，你可以展示之并选择一项：1.令此牌对其中一个目标造成的伤害+1；2.令任意名其他角色各摸一张牌；3.摸三张牌，然后此技能本回合失效。",

  ["tj102__qingshi-turn"] = "情势",
  ["qingshi1"] = "令此牌对其中一个目标伤害+1",
  ["qingshi2"] = "令任意名其他角色各摸一张牌",
  ["qingshi3"] = "摸三张牌，然后此技能本回合失效",
  ["#tj102__qingshi-invoke"] = "情势：请选择一项（当前使用牌为%arg）",
  ["#qingshi1-choose"] = "情势：令%arg对其中一名目标造成伤害+1",
  ["#qingshi2-choose"] = "情势：令任意名其他角色各摸一张牌",

}

tj102__qingshi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj102__qingshi.name) and player.phase == Player.Play and
      table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).trueName == data.card.trueName
      end) and
      not table.contains(player:getTableMark("tj102__qingshi-turn"), data.card.trueName)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = {"qingshi1", "qingshi2", "qingshi3", "Cancel"}
    local choices = table.simpleClone(all_choices)
    if #data.tos == 0 then
      table.remove(choices, 1)
    end
    if #room:getOtherPlayers(player, false) == 0 then
      table.removeOne(choices, "qingshi2")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj102__qingshi.name,
      prompt = "#tj102__qingshi-invoke:::"..data.card:toLogString(),
      all_choices = all_choices,
    })
    if choice == "qingshi1" then
      local to = room:askToChoosePlayers(player, {
        targets = data.tos,
        min_num = 1,
        max_num = 1,
        prompt = "#qingshi1-choose:::"..data.card:toLogString(),
        skill_name = tj102__qingshi.name,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to, choice = choice})
        return true
      end
    elseif choice == "qingshi2" then
      local tos = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 9,
        prompt = "#qingshi2-choose:::"..data.card:toLogString(),
        skill_name = tj102__qingshi.name,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        event:setCostData(self, {tos = tos, choice = choice})
        return true
      end
    elseif choice == "qingshi3" then
      event:setCostData(self, {choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj102__qingshi-turn", data.card.trueName)
    if event:getCostData(self).choice == "qingshi1" then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj102__qingshi_data = data.extra_data.tj102__qingshi_data or {}
      table.insert(data.extra_data.tj102__qingshi_data, {player, event:getCostData(self).tos[1]})
    elseif event:getCostData(self).choice == "qingshi2" then
      local tos = event:getCostData(self).tos
      for _, p in ipairs(tos) do
        if not p.dead then
          p:drawCards(1, tj102__qingshi.name)
        end
      end
    elseif event:getCostData(self).choice == "qingshi3" then
      room:invalidateSkill(player, tj102__qingshi.name, "-turn")
      player:drawCards(3, tj102__qingshi.name)
    end
  end,
})

tj102__qingshi:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and data.card and player.room.logic:damageByCardEffect() then
      local room = player.room
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event == nil then return end
      local use = use_event.data
      if use.extra_data and use.extra_data.tj102__qingshi_data then
        return table.find(use.extra_data.tj102__qingshi_data, function (info)
          return info[1] == player and info[2] == data.to
        end)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

-- AI: damage card aimed at an enemy -> +1 damage; otherwise feed 3+ teammates, else draw three
tj102__qingshi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if use and use.card.is_damage_card and table.contains(choices, "qingshi1") and
      table.find(use.tos, function(p) return ai:isEnemy(p) end) then
      return { "qingshi1" }, 1
    end
    local friends = #table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isFriend(p) end)
    if friends >= 3 and table.contains(choices, "qingshi2") then return { "qingshi2" }, 1 end
    if table.contains(choices, "qingshi3") then return { "qingshi3" }, 1 end
    return { choices[1] }, 0
  end,
})
tj102__qingshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):startsWith("#qingshi1") then
      local enemy = table.find(targets, function(p) return ai:isEnemy(p) end)
      return enemy and { enemy } or {}, 1
    end
    return table.filter(targets, function(p) return ai:isFriend(p) end), 1
  end,
})

return tj102__qingshi
