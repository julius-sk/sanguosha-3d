
local wuqian = fk.CreateSkill {
  name = "ofl__wuqian",
  related_skills = { "wushuang" },
}

Fk:loadTranslationTable{
  ["ofl__wuqian"] = "无前",
  [":ofl__wuqian"] = "出牌阶段，你可以移去两枚“暴怒”标记并选择一名其他角色，本回合你获得〖无双〗，其防具无效，你对其使用牌无距离次数限制。",

  ["@@ofl__wuqian-turn"] = "无前",
  ["#ofl__wuqian"] = "无前：移去两枚“暴怒”并选择一名角色，本回合你获得“无双”，其防具无效，你对其使用牌无距离次数限制",
}

wuqian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__wuqian",
  can_use = function(self, player)
    return player:getMark("@baonu") > 1
  end,
  card_num = 0,
  target_num = 1,
  target_filter = function(self, player, to_select, selected)
    return #selected < 1 and to_select ~= player
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:removePlayerMark(player, "@baonu", 2)
    room:addTableMarkIfNeed(player, "ofl__wuqian-turn", target)
    room:addPlayerMark(target, "@@ofl__wuqian-turn", 1)
    room:addPlayerMark(target, MarkEnum.MarkArmorNullified, 1)
    room:handleAddLoseSkills(player, "wushuang")

    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      room:removePlayerMark(target, "@@ofl__wuqian-turn", 1)
      room:removePlayerMark(target, MarkEnum.MarkArmorNullified, 1)
      room:handleAddLoseSkills(player, "-wushuang")
    end)
  end
})

wuqian:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("ofl__wuqian-turn"), to)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("ofl__wuqian-turn"), to)
  end,
})

return wuqian
