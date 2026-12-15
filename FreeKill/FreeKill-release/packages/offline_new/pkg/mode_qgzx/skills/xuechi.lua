
local xuechi = fk.CreateSkill {
  name = "xuechi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["xuechi"] = "血池",
  [":xuechi"] = "锁定技，你的回合结束时，令一名其他角色失去2点体力。",

  ["#xuechi-choose"] = "血池：令一名其他角色失去2点体力",

  ["$xuechi"] = "炼狱血池，需要你的奉献。",
}

xuechi:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuechi.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#xuechi-choose",
      skill_name = xuechi.name,
      cancelable = false,
    })[1]
    room:loseHp(to, 2, xuechi.name, player)
  end,
})

xuechi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:loseHp(p, 2, xuechi.name, ai.player)
      end,
    })
  end,
})

return xuechi
