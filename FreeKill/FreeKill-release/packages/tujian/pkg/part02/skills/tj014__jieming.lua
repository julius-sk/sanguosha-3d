-- General: 界荀彧 (tj014__jiexunyu) / Skill: 节命 (tj014__jieming)
-- adapted from ol/pkg/ol_ex/skills/jieming.lua (FreeKill community package, GPL-3.0)
local jieming = fk.CreateSkill{
  name = "tj014__jieming",
}

Fk:loadTranslationTable{
  ["tj014__jieming"] = "节命",
  [":tj014__jieming"] = "当你受到1点伤害或死亡时，你可以令一名角色摸X张牌，然后将手牌弃置至X张（X为其体力上限且至多为5）。",

  ["#tj014__jieming-choose"] = "节命：你可以令一名角色摸X张牌并将手牌弃至X张（X为其体力上限且至多为5）",

}

local jieming_spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj014__jieming-choose",
      skill_name = jieming.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    to:drawCards(math.min(to.maxHp, 5), jieming.name)
    if to.dead then return false end
    local x = to:getHandcardNum() - math.min(to.maxHp, 5)
    if x > 0 then
      player.room:askToDiscard(to, {
        min_num = x,
        max_num = x,
        include_equip = false,
        skill_name = jieming.name,
        cancelable = false,
      })
    end
  end,
}

jieming:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieming.name) and player == target
  end,
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = jieming_spec.on_cost,
  on_use = jieming_spec.on_use,
})

jieming:addEffect(fk.Death, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self, false, true)
  end,
  on_cost = jieming_spec.on_cost,
  on_use = jieming_spec.on_use,
})

-- AI: 令能多拿最多牌的队友（含自己）摸牌；没有能净赚的队友就不发动
jieming:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_gain = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and not p.dead then
        local gain = math.min(p.maxHp, 5) - p:getHandcardNum()
        if gain > best_gain then best, best_gain = p, gain end
      end
    end
    if best then return { best }, best_gain end
    return {}, 0
  end,
})

return jieming