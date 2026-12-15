-- 史阿 (tj357__shia) / 剑出 (tj357__jianchu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianchu.lua (FreeKill community package, GPL-3.0)

local tj357__jianchu = fk.CreateSkill {
  name = "tj357__jianchu",
  tags = { Skill.Wake },
  related_skills = { "tj357__jige" },
}

Fk:loadTranslationTable{
  ["tj357__jianchu"] = "剑出",
  [":tj357__jianchu"] = "觉醒技，当你于摸牌阶段外累计获得五张牌后，你回复1点体力并获得“击格”，本局游戏你的【闪】视为【杀】，且当你死亡时，你可以令一名其他角色获得“砺刃”。",

  ["#tj357__jianchu-choose"] = "剑出：你可以令一名其他角色获得“砺刃”",

}

tj357__jianchu:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj357__jianchu.name) and player.phase ~= Player.Draw and
      player:usedSkillTimes(tj357__jianchu.name, Player.HistoryGame) == 0 then
      local n = player:getMark(tj357__jianchu.name)
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          n = n + #move.moveInfo
        end
      end
      return n > 4
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, tj357__jianchu.name, 0)
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = tj357__jianchu.name,
    }
    if player.dead then return end
    room:handleAddLoseSkills(player, "tj357__jige")
    room:setPlayerMark(player, "tj357__jianchu_wake", 1)
    player:filterHandcards()
  end,

  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(tj357__jianchu.name, true) and
      player:getMark("tj357__jianchu_wake") == 0 and player.phase ~= Player.Draw
  end,
  on_refresh = function (self, event, target, player, data)
    local n = 0
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand then
        n = n + #move.moveInfo
      end
    end
    player.room:addPlayerMark(player, tj357__jianchu.name, n)
  end,
})

tj357__jianchu:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return player:hasSkill(tj357__jianchu.name) and player:getMark("tj357__jianchu_wake") > 0 and card.name == "jink" and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard("slash", to_select.suit, to_select.number)
  end,
})

tj357__jianchu:addEffect(fk.Death, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj357__jianchu.name, false, true) and
      player:getMark("tj357__jianchu_wake") > 0 and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj357__jianchu-choose",
      skill_name = tj357__jianchu.name,
      cancelable = true,
    })
    if #to > 0 then
      player:broadcastSkillInvoke(tj357__jianchu.name)
      room:notifySkillInvoked(player, self.name, "support")
      room:handleAddLoseSkills(to[1], "tj357__liren")
    end
  end,
})

-- AI：死亡时把“砺刃”交给体力最多的队友；没有队友就不给
tj357__jianchu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp > best.hp) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return tj357__jianchu
