-- General: 神钟会 (tj372__shenzhonghui) / Skill: 降祸 (tj372__jianghuo)
-- adapted from tenyear/pkg/tenyear_sp/skills/jianghuo.lua (FreeKill community package, GPL-3.0)
local tj372__jianghuo = fk.CreateSkill {
  name = "tj372__jianghuo",
  tags = { Skill.Wake },
  related_skills = { "tj372__lishi" },
}

Fk:loadTranslationTable{
  ["tj372__jianghuo"] = "降祸",
  [":tj372__jianghuo"] = "觉醒技，回合开始时，若所有角色均受到过伤害，你将所有“凛”移动到自己的武将牌上，并摸与“凛”等量的牌，然后增加1点体力上限，失去“凛界”，获得“立世”。",

}

tj372__jianghuo:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj372__jianghuo.name) and
      player:usedSkillTimes(tj372__jianghuo.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return table.every(player.room.alive_players, function(p)
      return #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == p
      end, Player.HistoryGame) > 0
    end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      local n = p:getMark("@tj372__lin")
      if n > 0 then
        room:removePlayerMark(p, "@tj372__lin", n)
        room:addPlayerMark(player, "@tj372__lin", n)
      end
    end
    if player:getMark("@tj372__lin") > 0 then
      player:drawCards(player:getMark("@tj372__lin"), tj372__jianghuo.name)
      if player.dead then return end
    end
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "-tj372__linjie|tj372__lishi")
  end,
})

return tj372__jianghuo
