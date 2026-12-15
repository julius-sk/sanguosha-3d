-- General: 薛灵芸 (tj069__xuelingyun) / Skill: 暗织
-- adapted from tenyear/pkg/tenyear_huicui/skills/anzhi.lua
local anzhi = fk.CreateSkill {
  name = "tj069__anzhi",
}

Fk:loadTranslationTable{
  ["tj069__anzhi"] = "暗织",
  [":tj069__anzhi"] = "出牌阶段或当你受到伤害后，你可以判定，若结果为：红色，重置“霞泪”；黑色，你可以令一名非当前回合角色获得本回合弃牌堆中的两张牌，然后此技能本回合失效。",

  ["#tj069__anzhi"] = "暗织：进行判定，红色重置“霞泪”，黑色可以令一名角色获得牌",
  ["#tj069__anzhi-choose"] = "暗织：你可以令一名非当前回合角色获得本回合进入弃牌堆的两张牌",
  ["#tj069__anzhi-give"] = "暗织：选择两张牌令 %dest 获得",

}

anzhi:addEffect("active", {
  anim_type = "support",
  prompt = "#tj069__anzhi",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local judge = {
      who = player,
      reason = anzhi.name,
      pattern = {
        [".|.|black,red"] = "good",
        [".|.|red"] = "red",
        [".|.|black"] = "black",
        ["else"] = "bad",
      },
    }
    room:judge(judge)
    if not judge.results then return end
    if table.contains(judge.results, "red") then
      room:setPlayerMark(player, "tj069__xialei-turn", 0)
    elseif table.contains(judge.results, "black") then
      room:invalidateSkill(player, anzhi.name, "-turn")
      local ids = {}
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              table.insertIfNeed(ids, info.cardId)
            end
          end
        end
      end, Player.HistoryTurn)
      ids = table.filter(ids, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #ids == 0 then return end
      local targets = room:getOtherPlayers(room.current, false)
      if #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(room.current, false),
        min_num = 1,
        max_num = 1,
        prompt = "#tj069__anzhi-choose",
        skill_name = anzhi.name,
      })
      if #to > 0 then
        to = to[1]
        if #ids > 2 then
          ids = room:askToChooseCards(player, {
            target = to,
            min = 2,
            max = 2,
            flag = { card_data = {{ "pile_discard", ids }} },
            skill_name = anzhi.name,
            prompt = "#tj069__anzhi-give::"..to.id,
          })
        end
        room:obtainCard(to, ids, false, fk.ReasonJustMove, player, anzhi.name, nil, { player })
      end
    end
  end,
})

anzhi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anzhi.name)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = anzhi.name,
      prompt = "#tj069__anzhi",
      cancelable = true,
      skip = true,
    })
    if success and dat then
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local skill = Fk.skills[anzhi.name]
    skill:onUse(player.room, {
      from = player,
    })
  end,
})

-- AI: the judge is free (red resets 霞泪, black lets a friend take two discarded cards), so judge whenever
-- possible, late in the play phase so the discard pile is fuller. The follow-up choose-players goes to a friend.
anzhi:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    return { {}, {} }, 10
  end,
})
anzhi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return best and { best } or {}, 1
  end,
})

return anzhi
