-- General: 谋苏飞 (tj247__mousufei) / Skill: 联翩
-- original (uses the 【影】 "shade" derived card through utility's getShade)
local U = require "packages.utility.utility"

local lianpian = fk.CreateSkill {
  name = "tj247__lianpian",
}

Fk:loadTranslationTable{
  ["tj247__lianpian"] = "联翩",
  [":tj247__lianpian"] = "①当一名角色使用同名牌连续指定同一角色为目标时，你可以获得一张【影】并将其交给一名本回合未以此法交给过的角色。②当你失去【影】时，你防止你下一次受到的伤害。",
  ["#tj247__lianpian-choose"] = "联翩：你可以获得一张【影】并将其交给一名本回合未以此法交给过的角色",
  ["@@tj247__lianpian_prevent"] = "联翩 防伤",
}

-- ① record every player's previous use (name + targets) and compare
lianpian:addEffect(fk.TargetSpecifying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lianpian.name) and data.firstTarget and
      data.use.extra_data and data.use.extra_data.tj247__lianpian and
      Fk.all_card_types["shade"] ~= nil and
      table.find(player.room.alive_players, function(p)
        return not table.contains(player:getTableMark("tj247__lianpian_given-turn"), p.id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not table.contains(player:getTableMark("tj247__lianpian_given-turn"), p.id)
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = lianpian.name,
      prompt = "#tj247__lianpian-choose",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(player, "tj247__lianpian_given-turn", to.id)
    local ids = U.getShade(room, 1)
    if #ids == 0 then return end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, lianpian.name, nil, true, player)
    if player.dead or to.dead or to == player then return end
    ids = table.filter(ids, function(id) return table.contains(player:getCardIds("h"), id) end)
    if #ids > 0 then
      room:obtainCard(to, ids, true, fk.ReasonGive, player, lianpian.name)
    end
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and data.firstTarget
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local name = data.card.trueName
    local tos = table.map(data.use.tos, Util.IdMapper)
    local last = player:getTableMark("tj247__lianpian_last")
    if #last == 2 and last[1] == name and table.hasIntersection(last[2], tos) then
      data.use.extra_data = data.use.extra_data or {}
      data.use.extra_data.tj247__lianpian = true
    end
    room:setPlayerMark(player, "tj247__lianpian_last", { name, tos })
  end,
})

-- ② losing a 【影】 prevents the next damage
lianpian:addEffect(fk.AfterCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(lianpian.name) or player:getMark("@@tj247__lianpian_prevent") > 0 then return false end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            Fk:getCardById(info.cardId, true).trueName == "shade" then
            return true
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj247__lianpian_prevent", 1)
  end,
})

lianpian:addEffect(fk.DetermineDamageInflicted, {
  is_delay_effect = true,
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj247__lianpian_prevent") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj247__lianpian_prevent", 0)
    data:preventDamage()
  end,
})

-- 【影】是废牌：留给自己（失去时防伤），否则塞给手牌最多的敌人占手牌上限
lianpian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if table.contains(targets, ai.player) then return { ai.player }, 1 end
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    return best and { best } or {}, 1
  end,
})

return lianpian
