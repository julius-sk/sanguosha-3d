
local yuanlin = fk.CreateSkill {
  name = "yuanlin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["yuanlin"] = "渊临",
  [":yuanlin"] = "锁定技，每轮开始时，令所有其他角色依次判定【闪电】；其他角色的判定阶段，令其判定【闪电】；"..
  "每有一名角色受到雷电伤害，你摸一张牌或回复1点体力。",
}

yuanlin:addEffect(fk.RoundStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuanlin.name)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        local judge = JudgeData:new {
          who = p,
          reason = "lightning",
          pattern = ".|2~9|spade",
        }
        room:judge(judge)
        if judge:matchPattern() then
          room:damage{
            to = p,
            damage = 3,
            damageType = fk.ThunderDamage,
            skillName = "lightning_skill",
          }
        end
      end
    end
  end,
})

yuanlin:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(yuanlin.name) and target.phase == Player.Judge and
      not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local judge = JudgeData:new {
      who = target,
      reason = "lightning",
      pattern = ".|2~9|spade",
    }
    room:judge(judge)
    if judge:matchPattern() then
      room:damage{
        to = target,
        damage = 3,
        damageType = fk.ThunderDamage,
        skillName = "lightning_skill",
      }
    end
  end,
})

yuanlin:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuanlin.name) and data.damageType == fk.ThunderDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1" }
    if player:isWounded() then
      table.insert(choices, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = yuanlin.name,
    })
    if choice == "draw1" then
      player:drawCards(1, yuanlin.name)
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = yuanlin.name,
      }
    end
  end,
})

return yuanlin
