-- General: tj211__jiexusheng (界徐盛)  Skill: 铁壁
-- original

local tiebi = fk.CreateSkill {
  name = "tj211__tiebi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj211__tiebi"] = "铁壁",
  [":tj211__tiebi"] = "锁定技，当你成为伤害牌的目标后，若你不是此牌的唯一目标，你获得一点护甲并摸一张牌。",
}

tiebi:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tiebi.name) and data.card.is_damage_card and
      not data:isOnlyTarget(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeShield(player, 1)
    if not player.dead then
      player:drawCards(1, tiebi.name)
    end
  end,
})

return tiebi
