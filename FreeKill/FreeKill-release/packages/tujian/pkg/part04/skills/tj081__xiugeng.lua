-- General: tj081__shiguoyuan (势国渊)  Skill: 修耕
-- adapted from mobile/pkg/mobile_bingshi/skills/xiugeng.lua (FreeKill community package, GPL-3.0)

local tj081__xiugeng = fk.CreateSkill {
  name = "tj081__xiugeng",
}

Fk:loadTranslationTable{
  ["tj081__xiugeng"] = "修耕",
  [":tj081__xiugeng"] = "回合开始时，你可以记录至多两名角色的手牌数。若如此做，这些角色的下个摸牌阶段开始时，若其手牌数不大于/不小于记录值，其摸两张牌/手牌上限+2。",

  ["#tj081__xiugeng-choose"] = "修耕：你可记录至多两名角色的手牌数，这些角色将摸牌或加手牌上限",
  ["@tj081__xiugeng_record"] = "修耕",

}

tj081__xiugeng:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj081__xiugeng.name)
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 2,
        targets = player.room:getAlivePlayers(false),
        skill_name = tj081__xiugeng.name,
        prompt = "#tj081__xiugeng-choose",
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      player.room:setPlayerMark(p, "@tj081__xiugeng_record", tostring(p:getHandcardNum()))
    end
  end,
})

tj081__xiugeng:addEffect(fk.EventPhaseStart, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Draw and player:getMark("@tj081__xiugeng_record") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local record = tonumber(player:getMark("@tj081__xiugeng_record"))
    room:setPlayerMark(player, "@tj081__xiugeng_record", 0)
    local n = player:getHandcardNum()
    if n <= record then
      player:drawCards(2, tj081__xiugeng.name)
    end

    if n >= record then
      room:addPlayerMark(player, MarkEnum.AddMaxCards, 2)
    end
  end,
})

-- AI：两种结果都是增益，记录自己和一名队友
tj081__xiugeng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = {}
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p == ai.player then table.insert(tos, 1, p) elseif ai:isFriend(p) then table.insert(tos, p) end
    end
    return table.slice(tos, 1, 3), 1
  end,
})

return tj081__xiugeng
