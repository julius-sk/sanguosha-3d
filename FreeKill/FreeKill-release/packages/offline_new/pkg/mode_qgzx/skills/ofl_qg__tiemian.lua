
local tiemian = fk.CreateSkill {
  name = "ofl_qg__tiemian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__tiemian"] = "铁面",
  [":ofl_qg__tiemian"] = "锁定技，你登场时将手牌摸至八张。你成为红色【杀】的目标后，进行一次判定，"..
  "若结果不为<font color='red'>♥</font>，此【杀】对你无效。",
}

tiemian:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tiemian.name) and
      data.num < 8
  end,
  on_use = function (self, event, target, player, data)
    data.num = 8
  end,
})

tiemian:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tiemian.name) and
      data.card.trueName == "slash" and data.card.color == Card.Red
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = tiemian.name,
      pattern = ".|.|^heart",
    }
    room:judge(judge)
    if judge:matchPattern() then
      data:setNullified(player)
    end
  end,
})

return tiemian
