
local yijue = fk.CreateSkill{
  name = "ofl__yijue",
  tags = { Skill.AttachedKingdom },
  attached_kingdom = { "shu" },
}

Fk:loadTranslationTable{
  ["ofl__yijue"] = "义绝",
  [":ofl__yijue"] = "蜀势力技，出牌阶段限一次，你可以与一名角色拼点，若你赢，其本回合不能使用或打出手牌；"..
  "若你没赢，你可以令其回复1点体力。",

  ["#ofl__yijue"] = "义绝：与一名角色拼点，若赢，其本回合不能使用手牌；若没赢，可以令其回复体力",
  ["@@ofl__yijue-turn"] = "义绝",
  ["#ofl__yijue-recover"] = "义绝：是否令 %dest 回复1点体力？",

  ["$ofl__yijue1"] = "关某，向来恩怨分明！",
  ["$ofl__yijue2"] = "恩已断，义当绝！",
}

yijue:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__yijue",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yijue.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({target}, yijue.name)
    if player.dead or target.dead then return end
    if pindian.results[target].winner == player then
      room:setPlayerMark(target, "@@ofl__yijue-turn", 1)
    elseif target:isWounded() and
      room:askToSkillInvoke(player, {
        skill_name = yijue.name,
        prompt = "#ofl__yijue-recover::"..target.id,
      }) then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = yijue.name,
      }
    end
  end
})

yijue:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("@@ofl__yijue-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    if player:getMark("@@ofl__yijue-turn") > 0 then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
})

return yijue
