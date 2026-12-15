-- General: tj361__jiejiping (界吉平)  Skill: 指誓
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhishi.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：每轮开始时秘密选择（隐藏标记，本轮有效）；只在其进入濒死状态时触发；
-- 每轮限一次，其以此法摸牌后可令其将体力值回复至1。

local zhishi = fk.CreateSkill {
  name = "tj361__zhishi",
}

Fk:loadTranslationTable{
  ["tj361__zhishi"] = "指誓",
  [":tj361__zhishi"] = "每轮开始时，你可以秘密选择一名角色。该角色进入濒死状态时，你可以移去任意张“疠”，令其摸等量张牌。每轮限一次，当该角色以此方式摸牌后，你可令其将体力值回复至1。",

  ["#tj361__zhishi-choose"] = "指誓：你可以秘密选择一名角色，本轮其进入濒死状态时，你可以移去“疠”令其摸牌",
  ["#tj361__zhishi-invoke"] = "指誓：你可以移去任意张“疠”，令 %dest 摸等量的牌",
  ["#tj361__zhishi-recover"] = "指誓：是否令 %dest 将体力值回复至1？",
}

zhishi:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhishi.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj361__zhishi-choose",
      skill_name = zhishi.name,
      cancelable = true,
      no_indicate = true,
    })
    if #to > 0 then
      -- 秘密选择：不指示目标，cost data 里也不放 tos
      event:setCostData(self, { to = to[1].id })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    -- 不带 @ 的标记不显示；-round 后缀在轮次结束时自动清除
    player.room:setPlayerMark(player, "tj361__zhishi-round", event:getCostData(self).to)
  end,
})

zhishi:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhishi.name) and player:getMark("tj361__zhishi-round") == target.id and not target.dead and
      #player:getPile("tj361__li") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = false,
      pattern = ".|.|.|tj361__li",
      prompt = "#tj361__zhishi-invoke::" .. target.id,
      skill_name = zhishi.name,
      expand_pile = "tj361__li",
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, zhishi.name, nil, true, player)
    if target.dead then return end
    target:drawCards(#cards, zhishi.name)
    -- 每轮限一次：令其将体力值回复至1
    if target.dead or player.dead or target.hp >= 1 or player:getMark("tj361__zhishi_recover-round") > 0 then return end
    if room:askToSkillInvoke(player, {
      skill_name = zhishi.name,
      prompt = "#tj361__zhishi-recover::" .. target.id,
    }) then
      room:setPlayerMark(player, "tj361__zhishi_recover-round", 1)
      room:recover{
        who = target,
        num = 1 - target.hp,
        recoverBy = player,
        skillName = zhishi.name,
      }
    end
  end,
})

-- 每轮秘密选体力最低的友方（含自己）；其濒死时移去全部“疠”让其摸牌，再回复至 1
zhishi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p.hp + p.shield < best.hp + best.shield) then best = p end
    end
    return { best or ai.player }, 1
  end,
})
zhishi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return cards, 1
  end,
})
zhishi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    return to == nil or ai:isFriend(to)
  end,
})

return zhishi
