
local heming = fk.CreateSkill {
  name = "heming",
}

Fk:loadTranslationTable{
  ["heming"] = "和鸣",
  [":heming"] = "游戏开始时，你选择一名男性角色。每轮限一次，你发动〖舞槊〗结算后，若该角色与你攻击范围相同，"..
  "你与其各摸两张牌并令其执行一次〖舞槊〗中对应攻击范围的效果。",

  ["#heming-choose"] = "和鸣：选择一名男性角色",
  ["@[chara]heming"] = "和鸣",

  ["$heming1"] = "倾郎心，许君身。",
  ["$heming2"] = "世间只与郎君好。",
}

heming:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(heming.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:isMale()
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:isMale()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#heming-choose",
      skill_name = heming.name,
      cancelable = false,
    })
    room:setPlayerMark(player, "@[chara]heming", to[1].id)
  end,
})

heming:addEffect(fk.AfterSkillEffect, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(heming.name) and
      data.skill:getSkeleton().name == "wushuo" and player:usedEffectTimes(self.name, Player.HistoryRound) == 0 then
      local to = player.room:getPlayerById(player:getMark("@[chara]heming"))
      return to and not to.dead and to:getAttackRange() == player:getAttackRange()
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(player:getMark("@[chara]heming"))
    player:drawCards(2, heming.name)
    if to.dead then return end
    to:drawCards(2, heming.name)
    if to.dead then return end
    local n = to:getAttackRange()
    if n < 1 then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = "wushuo",
      }
      --room:invalidateSkill(player, "wushuo", "-turn")
    elseif n == 1 then
      to:drawCards(2, "wushuo")
    elseif n == 2 then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).trueName == "slash"
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, to, fk.ReasonJustMove, "wushuo", nil, false, to,
          "@@wushuo-inhand")
      end
    elseif n == 3 then
      if #room:canMoveCardInBoard() > 0 then
        local targets = room:askToChooseToMoveCardInBoard(to, {
          prompt = "#wushuo-move",
          skill_name = "wushuo",
          cancelable = true,
        })
        if #targets == 2 then
          room:askToMoveCardInBoard(to, {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = "wushuo",
          })
        end
      end
    elseif n > 3 then
      local p = room:askToChoosePlayers(to, {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = "wushuo",
        prompt = "#wushuo-damage",
        cancelable = false,
      })[1]
      room:damage{
        from = to,
        to = p,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = "wushuo",
      }
      --room:invalidateSkill(player, "wushuo", "-turn")
    end
  end,
})

return heming
