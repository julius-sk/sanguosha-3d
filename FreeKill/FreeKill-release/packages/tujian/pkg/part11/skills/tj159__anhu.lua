-- Unit: 白毦兵 (tj159__baierbing) / Skill: 暗护 (tj159__anhu)  -- original
-- ②「你令该角色摸一张牌」的「该角色」按造成伤害的围攻角色处理。
local S = require "packages.tujian.pkg.summon_util"

local anhu = fk.CreateSkill {
  name = "tj159__anhu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj159__anhu"] = "暗护",
  [":tj159__anhu"] = "锁定技，阵法技，①与你处于同一队列的其他角色受到伤害时，若你体力值大于1，你令该伤害-1，然后你失去1点体力，伤害来源弃置一张牌。若你位于伤害来源与该队列角色之间，伤害来源再随机弃置一张牌。②当围攻角色对被围攻角色造成伤害后，若你是此围攻关系中的围攻角色，你令该角色摸一张牌，若其体力不大于你，你令其回复一点体力。③你无法成为体力值大于你的非同一阵法的角色使用牌的目标。",
}

anhu:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(anhu.name) and target ~= player and player.hp > 1 and S.inFormation(player, target)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local between = from and not from.dead and S.between(player, from, target)
    data:changeDamage(-1)
    room:loseHp(player, 1, anhu.name)
    if from and not from.dead and not from:isNude() then
      room:askToDiscard(from, {
        min_num = 1, max_num = 1, include_equip = true, skill_name = anhu.name, cancelable = false,
      })
      if between and not from.dead then
        local ids = table.filter(from:getCardIds("he"), function(id) return not from:prohibitDiscard(id) end)
        if #ids > 0 then
          room:throwCard(table.random(ids, 1), anhu.name, from, from)
        end
      end
    end
  end,
})

anhu:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not (target and player:hasSkill(anhu.name) and not target.dead) then return false end
    local partner = S.siegePartner(target, data.to)
    return partner ~= nil and (target == player or partner == player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, anhu.name)
    if not target.dead and target.hp <= player.hp and target:isWounded() then
      room:recover{ who = target, num = 1, recoverBy = player, skillName = anhu.name }
    end
  end,
})

anhu:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and to:hasSkill(anhu.name) and from ~= to and from.hp > to.hp and not S.inFormation(to, from)
  end,
})

return anhu
