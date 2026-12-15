-- 护心镜（图鉴覆盖版，4v4 牌堆用这张）。规则照搬应变篇：
-- 当你受到大于1点的伤害或致命伤害时，你可以将装备区里的【护心镜】置入弃牌堆，防止此伤害。
--
-- 与 gamemode 包原版（#breastplate_skill）的区别，都是「有时候不触发」的原因（用户 2026-12-14 实战反馈）：
-- 1. 原版在 fk.DamageInflicted 判断伤害值。引擎按座次（从当前回合角色起）逐个角色结算这个时机，
--    受伤者轮过之后，坐在他后面的角色还能在同一时机给这次伤害 +1（例如【绝勋】：横置角色受到的属性伤害 +1）。
--    这时 1 点伤害已经变成 2 点（或已致命），但护心镜早已判断过「1 点、不致命」，不会再被询问。
--    改到 fk.DetermineDamageInflicted（「确定受到伤害时」，所有加伤都已结算完；白银狮子也用这个时机）。
-- 2. 原版没有 AI：电脑（含托管的玩家）对「是否发动」默认回答否，所以永远不用护心镜。这里补上。
local skill = fk.CreateSkill {
  name = "#tj__breastplate_skill",
  attached_equip = "tj__breastplate",
}

Fk:loadTranslationTable{
  ["#tj__breastplate_skill"] = "护心镜",
  ["#tj__breastplate-invoke"] = "护心镜：你将受到 %arg 点伤害，是否将【护心镜】置入弃牌堆，防止此伤害？",
}

skill:addEffect(fk.DetermineDamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      (data.damage > 1 or data.damage >= (player.hp + player.shield))
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#tj__breastplate-invoke:::" .. data.damage,
    })
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    local cards = table.filter(player:getCardIds("e"), function(id)
      return Fk:getCardById(id).name == skill.attached_equip
    end)
    if #cards > 0 then
      player.room:moveCards({
        ids = cards,
        from = player,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonPutIntoDiscardPile,
        skillName = skill.name,
      })
    end
  end,
})

-- AI：只在大于1点或致命时才会被问到，挡下来总是值得
skill:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return skill
