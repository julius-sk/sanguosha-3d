
local poshi = fk.CreateSkill {
  name = "ofl_ex__poshi",
  related_skills = { "ex__jizhi" },
}

Fk:loadTranslationTable{
  ["ofl_ex__poshi"] = "破势",
  [":ofl_ex__poshi"] = "出牌阶段开始时，若你有废除的武器/防具/坐骑/宝物栏，你本阶段可以执行对应的至多两项："..
  "使用【杀】的次数+2/摸两张牌/使用牌无距离限制/获得〖集智〗。",

  ["#ofl_ex__poshi-choice"] = "破势：你可以执行至多两项直到本阶段结束",
  ["ofl_ex__poshi_weapon"] = "使用【杀】次数+2",
  ["ofl_ex__poshi_armor"] = "摸两张牌",
  ["ofl_ex__poshi_horse"] = "使用牌无距离限制",
  ["ofl_ex__poshi_treasure"] = "获得“集智”",
}

poshi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(poshi.name) and player.phase == Player.Play and
      table.find(player.sealedSlots, function (slot)
        return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    if table.contains(player.sealedSlots, Player.WeaponSlot) then
      table.insert(choices, "ofl_ex__poshi_weapon")
    end
    if table.contains(player.sealedSlots, Player.ArmorSlot) then
      table.insert(choices, "ofl_ex__poshi_armor")
    end
    if table.contains(player.sealedSlots, Player.DefensiveRideSlot) or
      table.contains(player.sealedSlots, Player.OffensiveRideSlot) then
      table.insert(choices, "ofl_ex__poshi_horse")
    end
    if table.contains(player.sealedSlots, Player.TreasureSlot) then
      table.insert(choices, "ofl_ex__poshi_treasure")
    end
    local choice = room:askToChoices(player, {
      choices = choices,
      all_choices = { "ofl_ex__poshi_weapon", "ofl_ex__poshi_armor", "ofl_ex__poshi_horse", "ofl_ex__poshi_treasure" },
      min_num = 1,
      max_num = 2,
      skill_name = poshi.name,
      prompt = "#ofl_ex__poshi-choice",
      cancelable = true,
    })
    if #choice > 0 then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if table.contains(choice, "ofl_ex__poshi_weapon") then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", 2)
    end
    if table.contains(choice, "ofl_ex__poshi_armor") then
      player:drawCards(2, poshi.name)
      if player.dead then return end
    end
    if table.contains(choice, "ofl_ex__poshi_horse") then
      room:setPlayerMark(player, "ofl_ex__poshi_distance-phase", 1)
    end
    if table.contains(choice, "ofl_ex__poshi_treasure") then
      if not player:hasSkill("ex__jizhi", true) then
        room:handleAddLoseSkills(player, "ex__jizhi")
        room.logic:getCurrentEvent():findParent(GameEvent.Phase, true):addCleaner(function()
          room:handleAddLoseSkills(player, "-ex__jizhi")
        end)
      end
    end
  end,
})

poshi:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:getMark("ofl_ex__poshi_distance-phase") > 0 and card
  end,
})

return poshi
