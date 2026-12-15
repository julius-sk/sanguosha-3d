-- General: tj107__shiweiyan (势魏延)  Skill: tj107__kunfen (困奋)
-- adapted from sp/pkg/sp_jsp/skills/kunfen.lua (GPL-3.0)

local tj107__kunfen = fk.CreateSkill {
  name = "tj107__kunfen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj107__kunfen"] = "困奋",
  [":tj107__kunfen"] = "锁定技，结束阶段，你失去1点体力，然后摸两张牌。",

}

tj107__kunfen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj107__kunfen.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, tj107__kunfen.name)
    if not player.dead then
      player:drawCards(2, tj107__kunfen.name)
    end
  end,
})

return tj107__kunfen
