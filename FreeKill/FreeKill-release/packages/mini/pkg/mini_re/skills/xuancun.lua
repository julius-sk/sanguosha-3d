local xuancun = fk.CreateSkill {
  name = "mini__xuancun",
}

Fk:loadTranslationTable{
  ["mini__xuancun"] = "悬存",
  [":mini__xuancun"] = "其他角色回合结束时，若你的体力值大于手牌数，你可以令其摸X张牌（X为你体力值与手牌数之差）。",

  ["#mini__xuancun-invoke"] = "悬存：你可以令 %dest 摸%arg张牌",

  ["$mini__xuancun1"] = "存亡之际，将军休要迟疑。",
  ["$mini__xuancun2"] = "为保汉嗣，死而后已！",
}

xuancun:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuancun.name) and target ~= player and not target.dead and
      player.hp > player:getHandcardNum()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xuancun.name,
      prompt = "#mini__xuancun-invoke::"..target.id..":"..(player.hp - player:getHandcardNum()),
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(player.hp - player:getHandcardNum(), xuancun.name)
  end,
})

return xuancun
