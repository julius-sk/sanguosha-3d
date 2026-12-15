-- General: 戏志才 (tj042__xizhicai) / Skill: 天妒
-- adapted from standard/pkg/skills/tiandu.lua (FreeKill, GPL-3.0)
local tiandu = fk.CreateSkill {
  name = "tj042__tiandu",
}

Fk:loadTranslationTable{
  ["tj042__tiandu"] = "天妒",
  [":tj042__tiandu"] = "当你的判定牌生效后，你可以获得此牌。",
}

tiandu:addEffect(fk.FinishJudge, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tiandu.name) and
      data.card and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, tiandu.name)
  end,
})

-- AI：获得判定牌，有收益就发动（同官方天妒）
tiandu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local data = ai.room.logic:getCurrentEvent().data
    if not (data and data.card) then return true end
    return ai:getBenefitOfEvents(function(logic)
      logic:obtainCard(ai.player, data.card, true, fk.ReasonJustMove, ai.player, self.skill_name)
    end) > 0
  end,
})

return tiandu
