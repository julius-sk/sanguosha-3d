
local shuanghuai = fk.CreateSkill {
  name = "ofl_shi__shuanghuai",
}

Fk:loadTranslationTable{
  ["ofl_shi__shuanghuai"] = "霜怀",
  [":ofl_shi__shuanghuai"] = "每回合限一次，当你或与你距离1以内的其他角色受到伤害时，你可以选择一项："..
  "1.防止此伤害，你摸一张牌；2.令其从弃牌堆中获得一张【桃】。若该角色与你上次发动时目标相同，你与其各摸一张牌。"..
  "你每因此技能获得一张牌后，〖润微〗可展示牌数+1（至多为十张）。",

  ["ofl_shi__shuanghuai_prevent"] = "防止此伤害，你摸一张牌",
  ["ofl_shi__shuanghuai_peach"] = "令%dest从弃牌堆获得【桃】",
  ["@[chara]ofl_shi__shuanghuai"] = "霜怀",

  ["$ofl_shi__shuanghuai1"] = "女子有节，宁兰摧玉折，无负心违愿。",
  ["$ofl_shi__shuanghuai2"] = "谦则德之柄，顺则妇之行。",
  ["$ofl_shi__shuanghuai3"] = "颜子贵于能改，仲尼嘉其不贰，而况妇人者哉。",
}

shuanghuai:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shuanghuai.name) and
      player:usedSkillTimes(shuanghuai.name, Player.HistoryTurn) < 1 and
      target:compareDistance(player, 1, "<=")
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player,{
      choices = { "ofl_shi__shuanghuai_prevent", "ofl_shi__shuanghuai_peach::" .. target.id },
      skill_name = shuanghuai.name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local draw = player:getMark("@[chara]ofl_shi__shuanghuai") == target.id
    room:setPlayerMark(player, "@[chara]ofl_shi__shuanghuai", target.id)
    if choice == "ofl_shi__shuanghuai_prevent" then
      data:preventDamage()
      player:drawCards(1, shuanghuai.name)
    else
      local cards = room:getCardsFromPileByRule("peach", 1, "discardPile")
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonJustMove, shuanghuai.name, nil, true, player)
      end
    end
    if draw then
      if not player.dead then
        player:drawCards(1, shuanghuai.name)
      end
      if not target.dead then
        target:drawCards(1, shuanghuai.name)
      end
    end
  end,
})

shuanghuai:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(shuanghuai.name, true) and
      player:hasSkill("ofl_shi__runwei", true) and player:getMark("ofl_shi__runwei") < 5 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName == shuanghuai.name then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.skillName == shuanghuai.name then
        player.room:addPlayerMark(player, "ofl_shi__runwei", #move.moveInfo)
      end
    end
    player.room:setPlayerMark(player, "ofl_shi__runwei", math.min(player:getMark("ofl_shi__runwei"), 5))
  end,
})

shuanghuai:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@[chara]ofl_shi__shuanghuai", 0)
end)

return shuanghuai
