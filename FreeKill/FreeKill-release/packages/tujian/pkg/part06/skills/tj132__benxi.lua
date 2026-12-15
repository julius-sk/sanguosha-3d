-- General: tj132__zuwuyi (族吴懿)  Skill: tj132__benxi (奔袭)
-- adapted from tenyear/tenyear_ex/skills/benxi.lua
local benxi = fk.CreateSkill {
  name = "tj132__benxi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj132__benxi"] = "奔袭",
  [":tj132__benxi"] = "锁定技，你于回合内与其他角色的距离-X（X为你本回合使用的牌数）；当你于回合内使用目标唯一的【杀】或普通锦囊牌时，若你与其他角色的距离均为1，你选择至多两项：1.此牌无视防具；2.此牌不能被抵消；3.此牌每次造成伤害时，你摸一张牌；4.为此牌增加一个目标。",

  ["@tj132__benxi-turn"] = "奔袭",
  ["tj132__benxi_choice1"] = "额外指定一个目标",
  ["tj132__benxi_choice2"] = "无视防具",
  ["tj132__benxi_choice3"] = "不能被抵消",
  ["tj132__benxi_choice4"] = "此牌每次造成伤害时，你摸一张牌",
  ["#tj132__benxi-choose"] = "奔袭：请为此%arg额外指定一个目标",

}

benxi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(benxi.name) and player.room.current == player
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj132__benxi-turn", 1)
  end,
})

benxi:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(benxi.name) and player.room.current == player and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and data:isOnlyTarget(data.tos[1]) and
      table.every(player.room:getOtherPlayers(player, false), function (p)
        return player:distanceTo(p) == 1
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_choices = {
      "tj132__benxi_choice1",
      "tj132__benxi_choice2",
      "tj132__benxi_choice3",
      "tj132__benxi_choice4",
      "Cancel",
    }
    local choices = {}
    local choice = room:askToChoice(player, {
      choices = all_choices,
      skill_name = benxi.name,
    })
    if choice == "Cancel" then return end
    table.insert(choices, choice)
    table.removeOne(all_choices, choice)
    choice = room:askToChoice(player, {
      choices = all_choices,
      skill_name = benxi.name,
    })
    table.insert(choices, choice)
    if table.contains(choices, "tj132__benxi_choice1") then
      local targets = data:getExtraTargets()
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj132__benxi-choose:::"..data.card:toLogString(),
          skill_name = benxi.name,
          cancelable = true,
        })
        if #to > 0 then
          data:addTarget(to[1])
        end
      end
    end

    if table.contains(choices, "tj132__benxi_choice2") then
      for _, p in ipairs(room.alive_players) do
        room:addTableMark(p, MarkEnum.MarkArmorInvalidFrom, player.id)
      end
      room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true):addCleaner(function()
        for _, p in ipairs(room.alive_players) do
          room:removeTableMark(p, MarkEnum.MarkArmorInvalidFrom, player.id)
        end
      end)
    end

    if table.contains(choices, "tj132__benxi_choice3") then
      data.unoffsetableList = table.simpleClone(room.players)
    end

    if table.contains(choices, "tj132__benxi_choice4") then
      data.extra_data = data.extra_data or {}
      data.extra_data.ty_ex__benxi = player
    end
  end,
})

benxi:addEffect(fk.DetermineDamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not player.dead then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event then
        local use = use_event.data
        return use.extra_data and use.extra_data.ty_ex__benxi == player
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, benxi.name)
  end,
})

benxi:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@tj132__benxi-turn")
  end,
})

-- AI: only boost cards aimed at an enemy. Preference: extra target (another enemy around) > can't be offset >
-- ignore armour (slash vs armoured target) > draw on damage.
benxi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local to = e and e.data.tos[1]
    if not (to and ai:isEnemy(to)) then
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local card = e.data.card
    local order = {}
    local enemies = #table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
    if enemies > 1 and card.skill:getMinTargetNum(ai.player) < 2 then -- not for 借刀 (no victim for the new target)
      table.insert(order, "tj132__benxi_choice1")
    end
    table.insert(order, "tj132__benxi_choice3")
    if card.trueName == "slash" and #to:getEquipments(Card.SubtypeArmor) > 0 then
      table.insert(order, "tj132__benxi_choice2")
    end
    if card.is_damage_card then table.insert(order, "tj132__benxi_choice4") end
    for _, c in ipairs(order) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
  end,
})
-- the extra target: an enemy if the card hurts, chosen by simulation
benxi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return {} end
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = e.data.card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if not best then return {} end
    return { best }, best_val
  end,
})

return benxi
