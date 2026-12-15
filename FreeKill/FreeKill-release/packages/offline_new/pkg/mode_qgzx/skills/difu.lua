
local difu = fk.CreateSkill {
  name = "difu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["difu"] = "地府",
  [":difu"] = "锁定技，敌方角色出牌阶段开始时，若其手牌数大于其体力上限，则其将手牌其至与其体力上限相同。",
}

difu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(difu.name) and target:isEnemy(player) and target.phase == Player.Play and
      target:getHandcardNum() > target.maxHp
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local n = target:getHandcardNum() - target.maxHp
    player.room:askToDiscard(target, {
      min_num = n,
      max_num = n,
      include_equip = false,
      skill_name = difu.name,
      cancelable = false,
    })
  end,
})

return difu
