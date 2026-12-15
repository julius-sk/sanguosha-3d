-- General: 袁姬 (tj378__yuanji) / Skill: 镜花 (tj378__jinghua)
-- original（图鉴牌面与 OL「镜花」不同）
-- 取舍：「从牌堆将一张此花色的牌」随机取一张；「受到伤害时」用 DamageInflicted 时机；
-- 「交给一名角色」可以选自己（牌面没写「其他」）。
local jinghua = fk.CreateSkill {
  name = "tj378__jinghua",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj378__jinghua"] = "镜花",
  [":tj378__jinghua"] = "锁定技，你成为牌的目标时，若你武将牌上没有此花色的牌，则你从牌堆将一张此花色的牌置于你的武将牌上。你的回合结束或受到伤害时，你将武将牌上所有牌交给一名角色。",

  ["tj378__jinghua_pile"] = "镜花",
  ["#tj378__jinghua-give"] = "镜花：将武将牌上的所有“镜花”牌交给一名角色",
}

local PILE = "tj378__jinghua_pile"

jinghua:addEffect(fk.TargetConfirming, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jinghua.name) and data.card.suit ~= Card.NoSuit then
      return not table.find(player:getPile(PILE), function(id)
        return Fk:getCardById(id).suit == data.card.suit
      end) and table.find(player.room.draw_pile, function(id)
        return Fk:getCardById(id).suit == data.card.suit
      end) ~= nil
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(room.draw_pile, function(id)
      return Fk:getCardById(id).suit == data.card.suit
    end)
    if #ids > 0 then
      player:addToPile(PILE, table.random(ids), true, jinghua.name)
    end
  end,
})

local give = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinghua.name) and #player:getPile(PILE) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj378__jinghua-give",
      skill_name = jinghua.name,
      cancelable = false,
    })
    local to = tos[1] or player
    room:moveCardTo(player:getPile(PILE), Card.PlayerHand, to, fk.ReasonGive, jinghua.name, nil, true, player)
  end,
}

jinghua:addEffect(fk.TurnEnd, give)
jinghua:addEffect(fk.DamageInflicted, give)

-- AI（锁定技，交出“镜花”牌）：交给手牌最少的友方（含自己）。
jinghua:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    best = best or ai.player
    return { best }, 1
  end,
})

return jinghua
