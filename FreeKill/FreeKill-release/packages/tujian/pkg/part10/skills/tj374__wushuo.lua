-- General: 鲍三娘 (tj374__baosanniang) / Skill: 舞槊 (tj374__wushuo)
-- adapted from tenyear/pkg/tenyear_sp/skills/wushuo.lua (GPL-3.0)
local tj374__wushuo = fk.CreateSkill {
  name = "tj374__wushuo",
}

Fk:loadTranslationTable{
  ["tj374__wushuo"] = "舞槊",
  [":tj374__wushuo"] = "当你使用【杀】指定目标后，或成为【杀】的目标后，你可以令使用者的攻击范围本回合+1或-1。若其攻击范围：小于1，你回复1点体力且此技能本回合失效；等于1，你摸两张牌；等于2，你从牌堆中随机获得一张【杀】（不计入手牌上限且使用时无次数限制）；等于3，你可以移动场上的一张牌；大于3，你对一名角色造成1点火焰伤害且此技能本回合失效。",

  ["#tj374__wushuo-invoke"] = "舞槊：你可以令 %dest 本回合攻击范围+1或-1，然后根据其攻击范围执行效果",
  ["#tj374__wushuo-move"] = "舞槊：你可以移动场上一张牌",
  ["#tj374__wushuo-damage"] = "舞槊：对一名角色造成1点火焰伤害",
  ["@tj374__wushuo-turn"] = "攻击范围",
  ["@@tj374__wushuo-inhand"] = "舞槊",

}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "+1", "-1" },
      skill_name = tj374__wushuo.name,
      prompt = "#tj374__wushuo-invoke::"..data.from.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(data.from, "tj374__wushuo-turn", data.from:getMark("tj374__wushuo-turn") + (choice == "+1" and 1 or -1))
    if data.from:getMark("tj374__wushuo-turn") > 0 then
      room:setPlayerMark(data.from, "@tj374__wushuo-turn", "+"..data.from:getMark("tj374__wushuo-turn"))
    elseif data.from:getMark("tj374__wushuo-turn") < 0 then
      room:setPlayerMark(data.from, "@tj374__wushuo-turn", "-"..-data.from:getMark("tj374__wushuo-turn"))
    else -- fix 2026-12-14：变化回到 0 时清掉显示标记
      room:setPlayerMark(data.from, "@tj374__wushuo-turn", 0)
    end
    local n = data.from:getAttackRange()
    if n < 1 then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj374__wushuo.name,
      }
      room:invalidateSkill(player, tj374__wushuo.name, "-turn")
    elseif n == 1 then
      player:drawCards(2, tj374__wushuo.name)
    elseif n == 2 then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).trueName == "slash"
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, tj374__wushuo.name, nil, false, player,
          "@@tj374__wushuo-inhand")
      end
    elseif n == 3 then
      if #room:canMoveCardInBoard() > 0 then
        local targets = room:askToChooseToMoveCardInBoard(player, {
          prompt = "#tj374__wushuo-move",
          skill_name = tj374__wushuo.name,
          cancelable = true,
        })
        if #targets == 2 then
          room:askToMoveCardInBoard(player, {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = tj374__wushuo.name,
          })
        end
      end
    elseif n > 3 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = tj374__wushuo.name,
        prompt = "#tj374__wushuo-damage",
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = tj374__wushuo.name,
      }
      room:invalidateSkill(player, tj374__wushuo.name, "-turn")
    end
  end,
}

tj374__wushuo:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj374__wushuo.name) and
      data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj374__wushuo:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj374__wushuo.name) and
      data.card.trueName == "slash" and
      data.from and not data.from.dead
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj374__wushuo:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return from:getMark("tj374__wushuo-turn")
  end,
})

tj374__wushuo:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@tj374__wushuo-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

tj374__wushuo:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj374__wushuo-inhand") > 0
  end,
})

tj374__wushuo:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("@@tj374__wushuo-inhand") > 0
  end,
})

-- AI：按改完后使用者的攻击范围估收益：<1 回血（未受伤时不选）、=1 摸两张、=2 拿一张【杀】、=3 移动场上牌、>3 火焰伤害敌人；
-- 同等时敌人用【杀】选 -1、自己用选 +1。都不划算就不发动。
local function rangeValue(n, player)
  if n < 1 then return player:isWounded() and 150 or -1 end
  if n == 1 then return 120 end
  if n == 2 then return 70 end
  if n == 3 then return 20 end
  return 160
end
tj374__wushuo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local from = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]) or 0)
    if not from or not table.contains(choices, "+1") then
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local r = from:getAttackRange()
    local up = rangeValue(r + 1, ai.player) + (ai:isFriend(from) and 5 or -5)
    local down = rangeValue(r - 1, ai.player) + (ai:isFriend(from) and -5 or 5)
    if math.max(up, down) <= 0 then return { "Cancel" }, 0 end
    return { up >= down and "+1" or "-1" }, 1
  end,
})
-- 火焰伤害：选体力最少的敌人；没有敌人时（不可取消）选体力最多的非友方或自己以外的人。
tj374__wushuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if not best then
      for _, p in ipairs(targets) do
        if not ai:isFriend(p) then best = p break end
      end
    end
    if not best then
      for _, p in ipairs(targets) do
        if not best or p.hp > best.hp then best = p end
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj374__wushuo
