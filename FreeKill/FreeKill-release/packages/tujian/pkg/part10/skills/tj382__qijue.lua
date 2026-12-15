-- General: 杨奉 (tj382__yangfeng) / Skill: 歧抉 (tj382__qijue)
-- adapted from tenyear/pkg/tenyear_mou/skills/qijue.lua (GPL-3.0)
local tj382__qijue = fk.CreateSkill {
  name = "tj382__qijue",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj382__qijue"] = "歧抉",
  [":tj382__qijue"] = "限定技，有角色进入濒死状态时，你可以令其回复2点体力并摸两张牌，若其不为你，将“逐波”中的“造成”替换为“受到”；若其为你，将“逐波”的时机和角色修改为“你于回合外造成或受到伤害时”，并且不再需要失去体力。",

  ["#tj382__qijue-invoke"] = "歧抉：你可以令 %dest 回复2点体力并摸两张牌，你修改“逐波”",

}

-- 时机：进入濒死时（fk.EnterDying，target 为濒死角色），在任何人被询问出【桃】之前。
-- 引擎 Dying:main 先触发 EnterDying，再按座次逐个触发 AskForPeaches（那里的 target 是被询问的角色，不是濒死角色）。
-- 旧写法挂在 AskForPeaches 上，实际要等轮到濒死角色本人被求桃时才触发，前面座次的人已经被问过桃了。
tj382__qijue:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj382__qijue.name) and not target.dead and target.dying and target.hp < 1 and
      player:usedSkillTimes(tj382__qijue.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tj382__qijue.name,
      prompt = "#tj382__qijue-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover({
      who = target,
      num = 2,
      recoverBy = player,
      skillName = tj382__qijue.name
    })
    if not target.dead then
      target:drawCards(2, tj382__qijue.name)
    end
    if player:hasSkill("tj382__zhubo", true) then
      room:setPlayerMark(player, tj382__qijue.name, 1)
      if target == player then
        room:setPlayerMark(player, tj382__qijue.name, 2)
      end
    end
  end,
})

-- AI：限定技只救友方（含自己）；在求桃前发动，若是自己濒死且手里的【桃】/【酒】已够自救，就留着不用。
tj382__qijue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    if to == nil or not ai:isFriend(to) then return false end
    if to == ai.player then
      local n = #table.filter(ai.player:getCardIds("h"), function(cid)
        local name = Fk:getCardById(cid).trueName
        return name == "peach" or name == "analeptic"
      end)
      if n >= 1 - ai.player.hp then return false end
    end
    return true
  end,
})

return tj382__qijue
