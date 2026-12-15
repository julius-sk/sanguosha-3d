
local fuhun = fk.CreateSkill {
  name = "wzzz__fuhun",
  related_skills = { "ex__wusheng", "wzzz2__paoxiao" }
}

Fk:loadTranslationTable{
  ["wzzz__fuhun"] = "父魂",
  [":wzzz__fuhun"] = "你可以将两张手牌当一张【杀】使用或打出；当你于出牌阶段内以此法造成伤害后，你本回合获得〖武圣〗和〖咆哮〗。",

  ["#wzzz__fuhun"] = "父魂：将两张手牌当【杀】使用或打出",

  ["$wzzz__fuhun1"] = "不雪父仇，誓不罢休！",
  ["$wzzz__fuhun2"] = "承父遗志，横扫叛贼！",
}

fuhun:addEffect("viewas", {
  prompt = "#wzzz__fuhun",
  pattern = "slash",
  handly_pile = true,
  filter_pattern = {
    min_num = 2,
    max_num = 2,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = fuhun.name
    c:addSubcards(cards)
    return c
  end,
})

fuhun:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuhun.name) and
      data.card and table.contains(data.card.skillNames, fuhun.name) and
      player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = {}
    for _, skill_name in ipairs({ "ex__wusheng", "wzzz2__paoxiao" }) do
      if not player:hasSkill(skill_name, true) then
        table.insert(skills, skill_name)
      end
    end
    if #skills > 0 then
      room:handleAddLoseSkills(player, table.concat(skills, "|"))
      room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
        room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"))
      end)
    end
  end,
})

return fuhun
