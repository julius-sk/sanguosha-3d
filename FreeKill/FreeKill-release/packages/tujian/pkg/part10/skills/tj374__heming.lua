-- General: 鲍三娘 (tj374__baosanniang) / Skill: 和鸣 (tj374__heming)
-- adapted from tenyear/pkg/tenyear_sp/skills/heming.lua (GPL-3.0)
local tj374__heming = fk.CreateSkill {
  name = "tj374__heming",
}

Fk:loadTranslationTable{
  ["tj374__heming"] = "和鸣",
  [":tj374__heming"] = "游戏开始时，你选择一名男性角色。每轮限一次，当你发动“舞槊”后，若其攻击范围与你相同，你与其各摸两张牌并令其执行一次“舞槊”对应的攻击范围的效果。",

  ["#tj374__heming-choose"] = "和鸣：选择一名男性角色",
  ["@[chara]tj374__heming"] = "和鸣",

}

tj374__heming:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj374__heming.name) and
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
      prompt = "#tj374__heming-choose",
      skill_name = tj374__heming.name,
      cancelable = false,
    })
    room:setPlayerMark(player, "@[chara]tj374__heming", to[1].id)
  end,
})

tj374__heming:addEffect(fk.AfterSkillEffect, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj374__heming.name) and
      data.skill:getSkeleton().name == "tj374__wushuo" and player:usedEffectTimes(self.name, Player.HistoryRound) == 0 then
      local to = player.room:getPlayerById(player:getMark("@[chara]tj374__heming"))
      return to and not to.dead and to:getAttackRange() == player:getAttackRange()
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(player:getMark("@[chara]tj374__heming"))
    player:drawCards(2, tj374__heming.name)
    if to.dead then return end
    to:drawCards(2, tj374__heming.name)
    if to.dead then return end
    local n = to:getAttackRange()
    if n < 1 then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = "tj374__wushuo",
      }
      --room:invalidateSkill(player, "tj374__wushuo", "-turn")
    elseif n == 1 then
      to:drawCards(2, "tj374__wushuo")
    elseif n == 2 then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).trueName == "slash"
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, to, fk.ReasonJustMove, "tj374__wushuo", nil, false, to,
          "@@tj374__wushuo-inhand")
      end
    elseif n == 3 then
      if #room:canMoveCardInBoard() > 0 then
        local targets = room:askToChooseToMoveCardInBoard(to, {
          prompt = "#tj374__wushuo-move",
          skill_name = "tj374__wushuo",
          cancelable = true,
        })
        if #targets == 2 then
          room:askToMoveCardInBoard(to, {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = "tj374__wushuo",
          })
        end
      end
    elseif n > 3 then
      local p = room:askToChoosePlayers(to, {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = "tj374__wushuo",
        prompt = "#tj374__wushuo-damage",
        cancelable = false,
      })[1]
      room:damage{
        from = to,
        to = p,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = "tj374__wushuo",
      }
      --room:invalidateSkill(player, "tj374__wushuo", "-turn")
    end
  end,
})

-- AI：游戏开始时选男性友方（手牌最多的那个），没有友方才选别人。
tj374__heming:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    best = best or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj374__heming
