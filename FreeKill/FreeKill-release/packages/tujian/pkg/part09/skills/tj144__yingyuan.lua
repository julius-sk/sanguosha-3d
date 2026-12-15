-- General: 马良 (tj144__maliang) / Skill: 应援
-- adapted from mobile/pkg/mobile_sp/skills/yingyuan.lua
local yingyuan = fk.CreateSkill {
  name = "tj144__yingyuan",
}

Fk:loadTranslationTable{
  ["tj144__yingyuan"] = "应援",
  [":tj144__yingyuan"] = "每个角色的回合限两次，当你使用的牌置入弃牌堆后，你可以将之交给一名其他角色。",

  ["#tj144__yingyuan-card"] = "应援：你可以将 %arg 交给一名其他角色",

}

yingyuan:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yingyuan.name) and
      player.room:getCardArea(data.card) == Card.Processing and
      player:usedSkillTimes(yingyuan.name, Player.HistoryTurn) < 2 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = yingyuan.name,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj144__yingyuan-card:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(data.card, Card.PlayerHand, to, fk.ReasonGive, yingyuan.name, nil, true, player)
  end,
})

-- AI: give the used card to the friend with the fewest hand cards; never to enemies
yingyuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, id in ipairs(ai.data[4].targets) do
      local p = ai.room:getPlayerById(id)
      if p ~= ai.player and ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then
        best = p
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return yingyuan
