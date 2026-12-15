
local lizhen = fk.CreateSkill{
  name = "ofl2__lizhen",
}

Fk:loadTranslationTable{
  ["ofl2__lizhen"] = "砺阵",
  [":ofl2__lizhen"] = "受伤角色的结束阶段，若其体力不小于你，你可以令其选择一项，然后你执行另一项：1.回复1点体力；2.摸两张牌。",

  ["#ofl2__lizhen-invoke"] = "砺阵：你可以令 %dest 选择回复1点体力或摸两张牌，你执行另一项",
  ["#ofl2__lizhen-choice"] = "砺阵：选择回复1点体力或摸两张牌，%src 执行另一项",
}

lizhen:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target.hp >= player.hp and player:hasSkill(lizhen.name) and target.phase == Player.Finish and
      target:isWounded() and not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = lizhen.name,
      prompt = "#ofl2__lizhen-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(target, {
      choices = { "recover", "draw2" },
      skill_name = lizhen.name,
      prompt = "#ofl2__lizhen-choice:"..player.id,
    })
    if choice == "recover" then
      room:recover{
        who = target,
        num = 1,
        recoverBy = target,
        skillName = lizhen.name,
      }
      if not player.dead then
        player:drawCards(2, lizhen.name)
      end
    else
      target:drawCards(2, lizhen.name)
      if not player.dead then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = lizhen.name,
        }
      end
    end
  end,
})

return lizhen
