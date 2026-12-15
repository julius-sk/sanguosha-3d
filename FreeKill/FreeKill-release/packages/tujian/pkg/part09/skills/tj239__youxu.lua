-- General: 孙茹 (tj239__sunru) / Skill: 忧恤
-- adapted from tenyear/pkg/tenyear_huicui/skills/youxu.lua
local youxu = fk.CreateSkill {
  name = "tj239__youxu",
}

Fk:loadTranslationTable{
  ["tj239__youxu"] = "忧恤",
  [":tj239__youxu"] = "一名角色的回合结束时，若其手牌数大于体力值，你可以展示其一张手牌并将之交给另一名角色。若获得牌的角色体力值为全场最低，其回复1点体力。",

  ["#tj239__youxu-invoke"] = "忧恤：你可以展示 %dest 的一张手牌，然后交给另一名角色",
  ["#tj239__youxu-choose"] = "忧恤：将 %arg 交给另一名角色",

}

youxu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(youxu.name) and target:getHandcardNum() > target.hp and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = youxu.name,
      prompt = "#tj239__youxu-invoke::" .. target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = youxu.name,
    })
    target:showCards(id)
    if player.dead or target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(target, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj239__youxu-choose:::" .. Fk:getCardById(id):toLogString(),
      skill_name = youxu.name,
      cancelable = false,
    })[1]
    room:moveCardTo(id, Card.PlayerHand, to, fk.ReasonGive, youxu.name, nil, true, player)
    if not to.dead and to:isWounded() and
      table.every(room:getOtherPlayers(to, false), function (p)
        return p.hp >= to.hp
      end) then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = youxu.name,
      }
    end
  end,
})

-- the player that should receive the shown card: a friend (not the owner) who would heal, else the friend with
-- the fewest hand cards
local function youxuReceiver(ai, owner, candidates)
  local room = ai.room
  local healer, poorest
  for _, p in ipairs(candidates) do
    if p ~= owner and ai:isFriend(p) then
      if p:isWounded() and table.every(room:getOtherPlayers(p, false), function(q) return q.hp >= p.hp end) then
        healer = p
      end
      if not poorest or p:getHandcardNum() < poorest:getHandcardNum() then poorest = p end
    end
  end
  return healer, poorest
end

-- AI: take a card from an enemy for a friend; from a friend only if another friend would heal.
youxu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[2] or ""):split(":"))[3] or "")
    local owner = id and ai.room:getPlayerById(id)
    if not owner then return false end
    local healer = youxuReceiver(ai, owner, ai.room.alive_players)
    if ai:isEnemy(owner) then return true end
    return healer ~= nil
  end,
})
youxu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local healer, poorest = youxuReceiver(ai, nil, targets)
    local pick = healer or poorest
    if not pick then
      for _, p in ipairs(targets) do
        if not pick or p:getHandcardNum() > pick:getHandcardNum() then pick = p end
      end
    end
    return { pick }, 1
  end,
})

return youxu
