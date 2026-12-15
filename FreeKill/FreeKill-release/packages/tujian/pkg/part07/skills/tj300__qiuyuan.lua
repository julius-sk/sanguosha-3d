-- General: 伏皇后 (tj300__fuhuanghou) / Skill: 求援
-- adapted from yj/pkg/yj2013/skills/qiuyuan.lua
local qiuyuan = fk.CreateSkill {
  name = "tj300__qiuyuan",
}

Fk:loadTranslationTable{
  ["tj300__qiuyuan"] = "求援",
  [":tj300__qiuyuan"] = "当你成为【杀】的目标时，你可以令出杀者以外至多3名其他角色，每人交给你一张【闪】，否则也成为此【杀】的目标，并在此【杀】结算后弃一张牌。",
  ["#tj300__qiuyuan-choose"] = "求援：令至多三名其他角色各交给你一张【闪】，否则其成为此【杀】额外目标且结算后弃一张牌",
  ["#tj300__qiuyuan-give"] = "求援：你需交给 %dest 一张【闪】，否则成为此【杀】额外目标，且此【杀】结算后弃一张牌",
  ["#tj300__qiuyuan-discard"] = "求援：请弃置一张牌",
}

local function qiuyuanTargets(player, data)
  return table.filter(player.room:getOtherPlayers(player, false), function(p)
    return p ~= data.from and not table.contains(data.use.tos, p)
  end)
end

qiuyuan:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiuyuan.name) and data.card.trueName == "slash" and
      not data.cancelled and #qiuyuanTargets(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      skill_name = qiuyuan.name,
      min_num = 1,
      max_num = 3,
      targets = qiuyuanTargets(player, data),
      prompt = "#tj300__qiuyuan-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, to in ipairs(event:getCostData(self).tos) do
      if player.dead then break end
      if not to.dead then
        local card = room:askToCards(to, {
          skill_name = qiuyuan.name,
          min_num = 1,
          max_num = 1,
          pattern = "jink",
          prompt = "#tj300__qiuyuan-give::" .. player.id,
          cancelable = true,
        })
        if #card > 0 then
          room:obtainCard(player, card, true, fk.ReasonGive, to, qiuyuan.name)
        else
          if not table.contains(data.use.tos, to) then
            data:addTarget(to, nil, true)
          end
          data.use.extra_data = data.use.extra_data or {}
          data.use.extra_data.tj300__qiuyuan = data.use.extra_data.tj300__qiuyuan or {}
          table.insertIfNeed(data.use.extra_data.tj300__qiuyuan, to.id)
        end
      end
    end
  end,
})

qiuyuan:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.tj300__qiuyuan and
      table.contains(data.extra_data.tj300__qiuyuan, player.id) and not player.dead and not player:isNude()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = qiuyuan.name,
      prompt = "#tj300__qiuyuan-discard",
      cancelable = false,
    })
  end,
})

-- 发动者：拉至多三名敌人（给闪就是送我闪，不给就挨同一张杀并弃牌）
qiuyuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return table.slice(tos, 1, 4), 1
  end,
})
-- 被要求者：有【闪】就交（比挨杀再弃一张牌划算）
qiuyuan:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return qiuyuan
