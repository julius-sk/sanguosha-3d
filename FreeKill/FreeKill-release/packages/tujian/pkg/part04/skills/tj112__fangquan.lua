-- General: 界刘禅 (tj112__jieliuchan) / Skill: 放权
-- adapted from ol/pkg/ol_ex/skills/fangquan.lua (GPL-3.0)
local fangquan = fk.CreateSkill {
  name = "tj112__fangquan",
}

Fk:loadTranslationTable{
  ["tj112__fangquan"] = "放权",
  [":tj112__fangquan"] = "你可以跳过出牌阶段，然后弃牌阶段开始时，选择场上一名其他角色，交给其任意张牌并令其获得一个额外的回合。",

  ["#tj112__fangquan-choose"] = "放权：选择一名其他角色，交给其任意张牌（可以不给），其获得一个额外回合",
}

local L = require "packages.tujian.pkg.part04.liuchan_util"

fangquan:addEffect(fk.EventPhaseChanging, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fangquan.name) and player == target and data.phase == Player.Play and not data.skipped
  end,
  on_use = function(self, event, target, player, data)
    data.skipped = true
    player.room:setPlayerMark(player, "tj112__fangquan-turn", 1)
  end,
})

fangquan:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Discard and
      player:getMark("tj112__fangquan-turn") > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj112__fangquan-turn", 0)
    L.doGive(player, fangquan.name)
  end,
})

-- AI：有队友才跳出牌阶段；弃牌阶段把用不上的手牌全交给最健康的队友，让其多一个回合
local function bestFriend(ai)
  local best
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    if ai:isFriend(p) and (not best or p.hp > best.hp or
      (p.hp == best.hp and p:getHandcardNum() > best:getHandcardNum())) then
      best = p
    end
  end
  return best
end

fangquan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return bestFriend(ai) ~= nil
  end,
})

local defensive = { jink = true, peach = true, analeptic = true, nullification = true }
fangquan:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local to = bestFriend(ai)
    if not (to and table.contains(ai:getEnabledTargets(), to)) then return {}, 1 end
    -- 自己留下至多「手牌上限」张防御牌，其余手牌都给队友
    local keep, give = 0, {}
    for _, id in ipairs(ai:getEnabledCards()) do
      if table.contains(ai.player:getCardIds("h"), id) then
        if defensive[Fk:getCardById(id).trueName] and keep < ai.player:getMaxCards() then
          keep = keep + 1
        else
          table.insert(give, id)
        end
      end
    end
    return give, 1
  end,
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local to = bestFriend(ai)
    if to and table.contains(targets, to) then return { to }, 1 end
    -- 没有队友时只能给敌人：挑手牌最少的
    table.sort(targets, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    return { targets[1] }, 1
  end,
})

return fangquan
