-- General: tj146__guansuo (关索)  Skill: tj146__dangxian (当先)
-- adapted from mobile/pkg/yj_ex/skills/dangxian.lua (GPL-3.0)
local dangxian = fk.CreateSkill {
  name = "tj146__dangxian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj146__dangxian"] = "当先",
  [":tj146__dangxian"] = "锁定技，回合开始时，你执行一个额外的出牌阶段并从牌堆中获得一张【杀】。",
}

dangxian:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dangxian.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getCardsFromPileByRule("slash", 1, "drawPile")
    if #cards > 0 then
      room:obtainCard(player, cards[1], true, fk.ReasonJustMove, player, dangxian.name)
      if player.dead then return false end
    end
    player:gainAnExtraPhase(Player.Play, dangxian.name)
  end,
})

return dangxian
