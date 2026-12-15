-- General: 军王平 (tj123__junwangping) / Skill: 迁射 (tj123__qianshe)  -- original
local S = require "packages.tujian.pkg.summon_util"

local qianshe = fk.CreateSkill {
  name = "tj123__qianshe",
}

Fk:loadTranslationTable{
  ["tj123__qianshe"] = "迁射",
  [":tj123__qianshe"] = "每轮限一次，当“无当飞军”单位座次变化后，你可以选择任意其本轮交换过座次的角色并视为对他们使用一张无视防具的【万箭齐发】，且因此受伤的角色不能在其下个回合内回复体力。",
  ["#tj123__qianshe-choose"] = "迁射：你可以选择任意名本轮与“无当飞军”交换过座次的角色，视为对他们使用无视防具的【万箭齐发】",
  ["@@tj123__qianshe"] = "迁射",
}

local function candidates(player)
  local card = Fk:cloneCard("archery_attack")
  card.skillName = qianshe.name
  return table.filter(player.room.alive_players, function(p)
    return p ~= player and p:getMark(S.SWAPPED) ~= 0 and not player:isProhibited(p, card)
  end)
end

qianshe:addEffect(S.UnitSeatChanged, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qianshe.name) and target.general == "tj123__wudangfeijun" and
      S.ownerOf(target) == player and player:usedSkillTimes(qianshe.name, Player.HistoryRound) == 0 and
      #candidates(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = candidates(player),
      min_num = 1,
      max_num = 99,
      prompt = "#tj123__qianshe-choose",
      skill_name = qianshe.name,
      cancelable = true,
    })
    if #tos > 0 then
      player.room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos
    for _, p in ipairs(tos) do room:addPlayerMark(p, MarkEnum.MarkArmorNullified) end
    local use = room:useVirtualCard("archery_attack", nil, player, tos, qianshe.name, true)
    for _, p in ipairs(tos) do room:removePlayerMark(p, MarkEnum.MarkArmorNullified) end
    if use and use.damageDealt then
      for _, p in ipairs(tos) do
        if use.damageDealt[p] and not p.dead then
          room:setPlayerMark(p, "@@tj123__qianshe", 1)
        end
      end
    end
  end,
})

qianshe:addEffect(fk.PreHpRecover, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj123__qianshe") > 0 and player.room.current == player
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})

qianshe:addEffect(fk.TurnEnd, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj123__qianshe") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj123__qianshe", 0)
  end,
})

-- AI：只选敌人作为【万箭齐发】的目标；没有敌人就不发动。
qianshe:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return tos, #tos > 0 and 1 or 0
  end,
})

return qianshe
