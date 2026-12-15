-- General: tj074__zhoubuyi (周不疑)  Skill: 十计
-- adapted from tenyear/pkg/tenyear_huicui/skills/shiji.lua

local shiji = fk.CreateSkill {
  name = "tj074__shiji",
}

Fk:loadTranslationTable{
  ["tj074__shiji"] = "十计",
  [":tj074__shiji"] = "一名角色的结束阶段，若其本回合未造成伤害，你可以声明一张普通锦囊牌（每轮每种牌名限一次），然后其可以将一张牌当你声明的牌使用（其不能对自己使用）。",

  ["#tj074__shiji-invoke"] = "十计：你可以声明一种普通锦囊牌，%dest 可以将一张牌当此牌使用（不能对其自己使用）",
  ["#tj074__shiji-use"] = "十计：你可以将一张牌当【%arg】使用",
}

shiji:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shiji.name) and target.phase == Player.Finish and not target.dead and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == target
      end) == 0 and
      #player:getTableMark("tj074__shiji-round") < #Fk:getAllCardNames("t") and
      not (#target:getHandlyIds() == 0 and target:isNude())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_names = Fk:getAllCardNames("t")
    local names = table.filter(all_names, function(name)
      local card = Fk:cloneCard(name)
      card.skillName = shiji.name
      return not table.contains(player:getTableMark("tj074__shiji-round"), name) and target:canUse(card)
    end)
    if #names == 0 then return false end
    local choice = room:askToChoice(player, {
      choices = names,
      all_choices = table.simpleClone(all_names),
      skill_name = shiji.name,
      prompt = "#tj074__shiji-invoke::" .. target.id,
      cancelable = true,
    })
    if choice ~= "Cancel" and choice ~= "" then
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMark(player, "tj074__shiji-round", choice)
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice,
      toast = true,
    }
    room:askToUseVirtualCard(target, {
      name = choice,
      skill_name = shiji.name,
      prompt = "#tj074__shiji-use:::" .. choice,
      cancelable = true,
      card_filter = {
        n = 1,
      },
    })
  end,
})

shiji:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and table.contains(card.skillNames, shiji.name) and from == to
  end,
})

-- 只给友方声明；挑能伤害/削弱敌人的锦囊
local SHIJI_PREF = { "snatch", "dismantlement", "duel", "archery_attack", "savage_assault", "fire_attack", "iron_chain" }
shiji:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3] or ""))
    if to and ai:isFriend(to) then
      for _, name in ipairs(SHIJI_PREF) do
        if table.contains(choices, name) then return { name }, 1 end
      end
    end
    return { "Cancel" }, 0
  end,
})
-- 被允许转化使用的一方：最便宜的一张牌，目标挑收益最高的
shiji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local ex = ai.data[4] or {}
    local name = (ex.choices or {})[1]
    if not name then return nil end
    local player = ai.player
    local cards = player:getCardIds("he")
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    if not id then return nil end
    local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
    local best, best_val = nil, 0
    if card.skill:getMinTargetNum(player) == 0 then
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = player, tos = card:getAvailableTargets(player, ex), card = card }
      end)
      if v > 0 then best, best_val = { { id }, {}, name }, v end
    else
      for _, p in ipairs(card:getAvailableTargets(player, ex)) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = { { id }, { p }, name }, v end
      end
    end
    return best, best_val
  end,
})

return shiji
