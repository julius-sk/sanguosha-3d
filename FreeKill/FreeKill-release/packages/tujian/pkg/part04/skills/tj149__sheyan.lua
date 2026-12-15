-- General: tj149__dongyun (董允)  Skill: 舍宴
-- adapted from ol/pkg/xinghe/skills/sheyan.lua (FreeKill community package, GPL-3.0)

local tj149__sheyan = fk.CreateSkill{
  name = "tj149__sheyan",
}

Fk:loadTranslationTable{
  ["tj149__sheyan"] = "舍宴",
  [":tj149__sheyan"] = "当你成为一张基本牌或普通锦囊牌的目标时，你可以为此牌增加一个目标或令此牌对其中一个目标无效（有效的目标数至少为1且以此法增加的目标无距离限制）。",

  ["#tj149__sheyan-choose"] = "舍宴：你可以为%arg增加一个目标，或令其对一个目标无效",

}

tj149__sheyan:addEffect(fk.TargetConfirming, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj149__sheyan.name) and (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and not data.cancelled then
      local targets = data:getExtraTargets({ bypass_distances = true })
      -- 牌面：令此牌对其中一个目标无效，有效的目标数至少为1
      local valid = table.filter(data.use.tos, function(p)
        return not table.contains(data.use.nullifiedTargets or {}, p)
      end)
      if #valid > 1 then
        table.insertTable(targets, valid)
      end
      if #targets > 0 then
        event:setCostData(self, {extra_data = targets})
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = event:getCostData(self).extra_data,
      skill_name = tj149__sheyan.name,
      prompt = "#tj149__sheyan-choose:::"..data.card:toLogString(),
      cancelable = true,
      extra_data = table.map(data.use.tos, Util.IdMapper),
      target_tip_name = "addandcanceltarget_tip",
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    if table.contains(data.use.tos, to) then
      data.use.nullifiedTargets = data.use.nullifiedTargets or {}
      table.insertIfNeed(data.use.nullifiedTargets, to)
    else
      data:addTarget(to)
    end
  end,
})

-- AI：伤害/控制类牌 → 令其对自己或队友无效，否则加一名敌人为目标；增益牌 → 加队友或令其对敌人无效。其他牌不发动。
local sheyan_bad = { dismantlement = true, snatch = true, indulgence = true, supply_shortage = true, collateral = true }
local sheyan_good = { peach = true, analeptic = true, ex_nihilo = true }
tj149__sheyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return {}, 0 end
    local card = e.data.card
    local bad = card.is_damage_card or sheyan_bad[card.trueName]
    local good = sheyan_good[card.trueName]
    if not bad and not good then return {}, 0 end
    local tos = ai.data[4].extra_data or {}
    local cands = ai:getEnabledTargets()
    local function pick(f) return table.find(cands, f) end
    local to
    if bad then
      to = pick(function(p) return p == ai.player and table.contains(tos, p.id) end)
        or pick(function(p) return ai:isFriend(p) and table.contains(tos, p.id) end)
        or pick(function(p) return ai:isEnemy(p) and not table.contains(tos, p.id) end)
    else
      to = pick(function(p) return ai:isFriend(p) and not table.contains(tos, p.id) end)
        or pick(function(p) return ai:isEnemy(p) and table.contains(tos, p.id) end)
    end
    return to and { to } or {}, 1
  end,
})

return tj149__sheyan
