-- General: tj175__huangwudie (黄舞蝶)  Skill: 铩雪
-- adapted from tenyear/pkg/tenyear_huicui/skills/shaxue.lua (FreeKill community package, GPL-3.0)

local tj175__shaxue = fk.CreateSkill {
  name = "tj175__shaxue",
}

Fk:loadTranslationTable{
  ["tj175__shaxue"] = "铩雪",
  [":tj175__shaxue"] = "你对其他角色造成伤害后，可以摸两张牌然后弃置X张牌（X为你计算与该角色的距离）。",

}

tj175__shaxue:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj175__shaxue.name) and data.to ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, tj175__shaxue.name)
    if player.dead or data.to.dead or player:isNude() then return end
    local n = player:distanceTo(data.to)
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = tj175__shaxue.name,
      cancelable = false,
    })
  end,
})

-- 摸二弃 X：X <= 2 才发动（目标已死时不用弃）
tj175__shaxue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    local to = e and e.data.to
    if not to or to.dead then return true end
    return ai.player:distanceTo(to) <= 2
  end,
})

return tj175__shaxue
