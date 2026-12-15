
local dingtian = fk.CreateSkill {
  name = "dingtian",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["dingtian"] = "定天",
  [":dingtian"] = "<a href='ctzy__confront'>对弈技</a>，每名角色的判定阶段开始时，若其判定区没有牌，令其判定，若为♠，"..
  "其受到1点无来源雷电伤害。",
}

dingtian:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dingtian.name) and target.phase == Player.Judge and
      #player.room:getAlivePlayers(false) == 2 and #target:getCardIds("j") == 0 and
      not data.phase_end and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = target,
      reason = dingtian.name,
      pattern = ".|.|spade",
    }
    room:judge(judge)
    if judge:matchPattern() then
      room:damage{
        to = target,
        damage = 1,
        damageType = fk.ThunderDamage,
        skillName = dingtian.name,
      }
    end
  end,
})

return dingtian
