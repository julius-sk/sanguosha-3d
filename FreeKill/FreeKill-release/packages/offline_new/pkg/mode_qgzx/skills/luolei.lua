
local luolei = fk.CreateSkill {
  name = "luolei",
}

Fk:loadTranslationTable{
  ["luolei"] = "落雷",
  [":luolei"] = "准备阶段，你可以对一名其他角色造成1点雷电伤害。",

  ["#luolei-choose"] = "落雷：你可以对一名角色造成1点雷电伤害",
}

luolei:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luolei.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#luolei-choose",
      skill_name = luolei.name,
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
      damageType = fk.ThunderDamage,
      skillName = luolei.name,
    }
  end,
})

luolei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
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
          damageType = fk.ThunderDamage,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return luolei
