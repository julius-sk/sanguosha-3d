-- General: tj262__panshu (潘淑)  Skill: 威仪
-- adapted from ol/pkg/qifu/skills/weiyi.lua (FreeKill community package, GPL-3.0)

local tj262__weiyi = fk.CreateSkill{
  name = "tj262__weiyi",
}

Fk:loadTranslationTable{
  ["tj262__weiyi"] = "威仪",
  [":tj262__weiyi"] = "每名角色限一次，当一名角色受到伤害后，若其体力值：不小于你，你可以令其失去1点体力；不大于你，你可以令其回复1点体力。",

  ["#tj262__weiyi-choice"] = "威仪：选择令 %dest 执行的一项",

}

tj262__weiyi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "tj262__weiyi_targets", 0)
end)

tj262__weiyi:addEffect(fk.Damaged, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj262__weiyi.name) and not target.dead and
      not table.contains(player:getTableMark("tj262__weiyi_targets"), target.id) and
      (target:isWounded() or target.hp >= player.hp)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {"Cancel"}
    if target.hp >= player.hp then
      table.insert(choices, "loseHp")
    end
    if target.hp <= player.hp and target:isWounded() then
      table.insert(choices, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj262__weiyi.name,
      prompt = "#tj262__weiyi-choice::"..target.id,
      all_choices = {"loseHp", "recover", "Cancel"},
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {tos = {target}, choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj262__weiyi_targets", target.id)
    if event:getCostData(self).choice == "loseHp" then
      room:notifySkillInvoked(player, tj262__weiyi.name, "offensive", {target.id})
      player:broadcastSkillInvoke(tj262__weiyi.name, 1)
      room:loseHp(target, 1, tj262__weiyi.name)
    else
      room:notifySkillInvoked(player, tj262__weiyi.name, "support", {target.id})
      player:broadcastSkillInvoke(tj262__weiyi.name, 2)
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = tj262__weiyi.name
      }
    end
  end,
})

-- 敌人失去体力，友方回复体力，否则取消
tj262__weiyi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3] or ""))
    if to then
      if ai:isEnemy(to) and table.contains(choices, "loseHp") then return { "loseHp" }, 1 end
      if ai:isFriend(to) and table.contains(choices, "recover") then return { "recover" }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

return tj262__weiyi
