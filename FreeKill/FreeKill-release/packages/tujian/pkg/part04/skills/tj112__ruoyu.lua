-- General: 界刘禅 (tj112__jieliuchan) / Skill: 若愚
-- adapted from ol/pkg/ol_ex/skills/ruoyu.lua (GPL-3.0)
local ruoyu = fk.CreateSkill {
  name = "tj112__ruoyu",
  tags = { Skill.Lord, Skill.Wake },
  related_skills = { "tj112__jijiang", "tj112__sishu" },
}

Fk:loadTranslationTable{
  ["tj112__ruoyu"] = "若愚",
  [":tj112__ruoyu"] = "主公技，觉醒技。准备阶段，若你是体力值最小的角色，你加1点体力上限，回复1点体力，然后获得“激将”和“思蜀”。",
}

ruoyu:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ruoyu.name) and
      player:usedSkillTimes(ruoyu.name, Player.HistoryGame) == 0 and player.phase == Player.Start
  end,
  can_wake = function(self, event, target, player, data)
    return table.every(player.room:getOtherPlayers(player, false), function(p) return p.hp >= player.hp end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{ who = player, num = 1, recoverBy = player, skillName = ruoyu.name }
    end
    if player.dead then return end
    room:handleAddLoseSkills(player, "tj112__jijiang|tj112__sishu")
  end,
})

return ruoyu
