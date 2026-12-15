
local sanchen = fk.CreateSkill{
  name = "wzzz__sanchen",
  related_skills = { "wzzz__pozhu" },
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__sanchen_1v2"
    else
      return "wzzz__sanchen_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__sanchen"] = "三陈",
  [":wzzz__sanchen"] = "出牌阶段限一次，你可以令一名角色摸三张牌然后弃置三张牌。若其未因此法弃置类别相同的牌，"..
  "则其摸一张牌并令此技能视为未发动过（不能选择此阶段已选择过的角色），然后你于此阶段内获得〖破竹〗。<br>"..
  "若为团队模式，增加描述：每回合至多对两名角色发动此技能。",

  [":wzzz__sanchen_role"] = "出牌阶段限一次，你可以令一名角色摸三张牌然后弃置三张牌。若其未因此法弃置类别相同的牌，"..
  "则其摸一张牌并令此技能视为未发动过（不能选择此阶段已选择过的角色），然后你于此阶段内获得〖破竹〗。",
  [":wzzz__sanchen_1v2"] = "出牌阶段限一次，你可以令一名角色摸三张牌然后弃置三张牌。若其未因此法弃置类别相同的牌，"..
  "则其摸一张牌并令此技能视为未发动过（不能选择此阶段已选择过的角色，每回合至多对两名角色发动），然后你于此阶段内获得〖破竹〗。",

  ["#wzzz__sanchen-discard"] = "三陈：弃置三张牌，若类别各不相同则你摸一张牌且 %src 可以再发动“三陈”、本阶段获得“破竹”",

  ["$wzzz__sanchen1"] = "怀长剑，曳长缨，今苍龙待缚，当试匣中青锋。",
  ["$wzzz__sanchen2"] = "今国朝府库充盈、王师秣兵，正乃全金瓯之时。",
}

sanchen:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#sanchen",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    if player:usedSkillTimes(sanchen.name, Player.HistoryPhase) == 0 then
      if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
        return #player:getTableMark("wzzz__sanchen-phase") < 2
      else
        return true
      end
    end
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not table.contains(player:getTableMark("wzzz__sanchen-phase"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "wzzz__sanchen-phase", target)
    target:drawCards(3, sanchen.name)
    local cards = room:askToDiscard(target, {
      min_num = 3,
      max_num = 3,
      include_equip = true,
      skill_name = sanchen.name,
      prompt = "#wzzz__sanchen-discard:"..player.id,
      cancelable = false,
      skip = true,
    })
    local typeMap = {}
    for _, id in ipairs(cards) do
      typeMap[tostring(Fk:getCardById(id).type)] = (typeMap[tostring(Fk:getCardById(id).type)] or 0) + 1
    end
    room:throwCard(cards, sanchen.name, target, target)
    for _, v in pairs(typeMap) do
      if v >= 2 then return end
    end
    if not target.dead then
      target:drawCards(1, sanchen.name)
    end
    if not player.dead then
      player:setSkillUseHistory(sanchen.name, 0, Player.HistoryPhase)
      room:handleAddLoseSkills(player, "wzzz__pozhu")
      room.logic:getCurrentEvent():findParent(GameEvent.Phase):addCleaner(function()
        room:handleAddLoseSkills(player, "-wzzz__pozhu")
      end)
    end
  end,
})

return sanchen
