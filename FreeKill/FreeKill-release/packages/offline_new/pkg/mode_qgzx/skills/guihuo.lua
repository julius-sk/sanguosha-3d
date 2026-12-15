
local guihuo = fk.CreateSkill {
  name = "guihuo",
}

Fk:loadTranslationTable{
  ["guihuo"] = "鬼火",
  [":guihuo"] = "结束阶段，你可以对一名其他角色造成1点伤害。",

  ["#guihuo-choose"] = "鬼火：你可以对一名角色造成1点伤害",
}

guihuo:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guihuo.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#guihuo-choose",
      skill_name = guihuo.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      skillName = guihuo.name,
    }
  end,
})

guihuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          from = ai.player,
          to = p,
          damage = 1,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return guihuo
