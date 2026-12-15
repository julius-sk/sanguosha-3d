-- General: 任婉 (tj085__renwan)
-- Skill: 纫霜 (tj085__renshuang)
-- adapted from tenyear/pkg/tenyear_huicui/skills/renshuang.lua

local tj085__renshuang = fk.CreateSkill {
  name = "tj085__renshuang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj085__renshuang"] = "纫霜",
  [":tj085__renshuang"] = "锁定技，你的体力值变为1时，复原你的武将牌并令一名其他角色本轮对你使用的下一张牌无效，然后你可以视为使用一张普通锦囊牌（每种牌名每轮限一次）。",

  ["@@tj085__renshuang-round"] = "纫霜",
  ["#tj085__renshuang-choose"] = "纫霜：令一名其他角色本轮对你使用的下一张牌无效",
  ["#tj085__renshuang-use"] = "纫霜：你可以视为使用一张普通锦囊牌",

}

local spec = {
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:reset()
    if player.dead then return end
    local others = room:getOtherPlayers(player, false)
    if #others > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = others,
        skill_name = tj085__renshuang.name,
        prompt = "#tj085__renshuang-choose",
        cancelable = false,
      })[1]
      if to then
        room:addTableMarkIfNeed(to, "@@tj085__renshuang-round", player.id)
      end
    end
    local use = room:askToUseVirtualCard(player, {
      name = player:getViewAsCardNames(tj085__renshuang.name, Fk:getAllCardNames("t"), nil, player:getTableMark("tj085__renshuang-round")),
      skill_name = tj085__renshuang.name,
      prompt = "#tj085__renshuang-use",
      cancelable = true,
      skip = true,
    })
    if use then
      room:addTableMark(player, "tj085__renshuang-round", use.card.trueName)
      room:useCard(use)
    end
  end
}

tj085__renshuang:addEffect(fk.HpChanged, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and data.num <= 0 and player:hasSkill(tj085__renshuang.name) and player.hp == 1
  end,
  on_use = spec.on_use,
})

tj085__renshuang:addEffect(fk.HpRecover, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj085__renshuang.name) and player.hp == 1
  end,
  on_use = spec.on_use,
})

-- the next card the chosen role uses on you this round has no effect
tj085__renshuang:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.from ~= player and
      table.contains(data.from:getTableMark("@@tj085__renshuang-round"), player.id)
  end,
  on_use = function (self, event, target, player, data)
    player.room:removeTableMark(data.from, "@@tj085__renshuang-round", player.id)
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    table.insertTableIfNeed(data.use.nullifiedTargets, data.use.tos)
    table.insertIfNeed(data.use.nullifiedTargets, player)
  end,
})

-- AI：让手牌最多的敌人下一张牌对你无效
tj085__renshuang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    best = best or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj085__renshuang
