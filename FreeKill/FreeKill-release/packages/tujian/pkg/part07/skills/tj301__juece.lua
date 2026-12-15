-- General: 界李儒 (tj301__jieliru) / Skill: 绝策 (tj301__juece)
-- adapted from ol/pkg/ol_exyj/skills/juece.lua (FreeKill community package, GPL-3.0)
local juece = fk.CreateSkill{
  name = "tj301__juece",
}

Fk:loadTranslationTable{
  ["tj301__juece"] = "绝策",
  [":tj301__juece"] = "结束阶段，你可以将一张牌当【落井下石】使用或对一名手牌数小于等于你的其他角色造成1点伤害。",

  ["tj301__juece_drowning"] = "将一张牌当【落井下石】使用",
  ["tj301__juece_damage"] = "对一名手牌数不大于你的其他角色造成1点伤害",
  ["#tj301__juece-drowning"] = "绝策：将一张牌当【落井下石】使用",
  ["#tj301__juece-choose"] = "绝策：你可以对一名手牌数不大于你的角色造成1点伤害",

}

local function damageTargets(player)
  return table.filter(player.room:getOtherPlayers(player, false), function (p)
    return p:getHandcardNum() <= player:getHandcardNum()
  end)
end

juece:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juece.name) and player.phase == Player.Finish and
      (#damageTargets(player) > 0 or (Fk.all_card_types["tj__stone"] ~= nil and not player:isNude()))
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if Fk.all_card_types["tj__stone"] ~= nil and not player:isNude() then
      table.insert(choices, "tj301__juece_drowning")
    end
    local targets = damageTargets(player)
    if #targets > 0 then
      table.insert(choices, "tj301__juece_damage")
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = juece.name,
    })
    if choice == "tj301__juece_drowning" then
      local use = room:askToUseVirtualCard(player, {
        name = "tj__stone",
        skill_name = juece.name,
        prompt = "#tj301__juece-drowning",
        card_filter = { n = 1, cards = player:getCardIds("he") },
        cancelable = true,
        skip = true,
      })
      if use then
        event:setCostData(self, {tos = use.tos, use = use})
        return true
      end
    elseif choice == "tj301__juece_damage" then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj301__juece-choose",
        skill_name = juece.name,
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    if cost.use then
      room:useCard(cost.use)
    else
      room:damage{
        from = player,
        to = cost.tos[1],
        damage = 1,
        skillName = juece.name,
      }
    end
  end,
})

-- AI (batch3): damage the lowest-hp enemy among those with <= our hand cards; 落井下石 branch is not used by the AI.
juece:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj301__juece_damage") and table.find(ai.room:getOtherPlayers(ai.player, false), function(p)
      return ai:isEnemy(p) and p:getHandcardNum() <= ai.player:getHandcardNum()
    end) then
      return { "tj301__juece_damage" }, 1
    end
    return { "Cancel" }, 0
  end,
})
juece:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local res = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    table.sort(res, function(a, b) return a.hp < b.hp end)
    if #res > 0 then return { res[1] }, 1 end
    return {}, 0
  end,
})

return juece
