
local didong = fk.CreateSkill {
  name = "didong",
}

Fk:loadTranslationTable{
  ["didong"] = "地动",
  [":didong"] = "结束阶段，你可以令一名其他角色将其武将牌翻面。",

  ["#didong-choose"] = "地动：你可以令一名其他角色翻面",
}

didong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(didong.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#didong-choose",
      skill_name = didong.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:turnOver()
  end,
})

didong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = didong.name,
      benefit_func = function (logic, p)
        logic:setPlayerProperty(p, "faceup", not p.faceup)
      end,
    })
  end,
})

return didong
