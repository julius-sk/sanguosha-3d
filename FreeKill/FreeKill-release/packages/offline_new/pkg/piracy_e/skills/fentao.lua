
local fentao = fk.CreateSkill {
  name = "ofl_shi__fentao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl_shi__fentao"] = "焚涛",
  [":ofl_shi__fentao"] = "锁定技，横置的其他角色受到属性伤害时，其选择一项：1.令此伤害+1；2.弃置所有手牌。",

  ["#ofl_shi__fentao-discard"] = "焚涛：弃置所有手牌，或点“取消”此伤害+1",

  ["$ofl_shi__fentao1"] = "以你我长志雄才，席卷九州。",
  ["$ofl_shi__fentao2"] = "江东星火，终要席卷天下。",
}

fentao:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(fentao.name) and
      data.damageType ~= fk.NormalDamage and target.chained
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room

    if player:getMark("@@ofl_shi__xiongzi") > 0 then
      data:changeDamage(1)
      target:throwAllCards("h", fentao.name)
      return false
    end

    if
      table.find(target:getCardIds("h"), function (id)
        return not target:prohibitDiscard(id)
      end) and
      room:askToSkillInvoke(target, {
        skill_name = fentao.name,
        prompt = "#ofl_shi__fentao-discard",
      })
    then
      target:throwAllCards("h", fentao.name)
    else
      data:changeDamage(1)
    end
  end,
})

return fentao
