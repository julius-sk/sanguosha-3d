-- 谋马钧 (tj046__moumajun) / 精益 (tj046__jingyi)
-- adapted from tenyear/pkg/tenyear_yj/skills/jingyi.lua (FreeKill community package, GPL-3.0); dying part original

local tj046__jingyi = fk.CreateSkill {
  name = "tj046__jingyi",
  tags = { Skill.Contract },
}

Fk:loadTranslationTable{
  ["tj046__jingyi"] = "精益",
  [":tj046__jingyi"] = "契定技，当有牌进入你的装备区后，你摸X张牌，然后弃置两张牌（X为你装备区内的牌数）。当你进入濒死时，若你装备区有牌，你可以重铸装备区内所有牌，然后你将体力回复至1点。",

  ["#tj046__jingyi-invoke"] = "精益：你可以重铸装备区内所有牌，然后将体力回复至1点",
}

-- Contract skill: once invoked, it becomes compulsory ("可以" is dropped)
local function contracted(player)
  return table.contains(player:getTableMark("contracted_skills"), tj046__jingyi.name)
end

tj046__jingyi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj046__jingyi.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip and #move.moveInfo > 0 then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "contracted_skills", tj046__jingyi.name)
    local n = #player:getCardIds("e")
    if n > 0 then
      player:drawCards(n, tj046__jingyi.name)
    end
    if player.dead then return end
    room:askToDiscard(player, {
      min_num = 2,
      max_num = 2,
      include_equip = true,
      skill_name = tj046__jingyi.name,
      cancelable = false,
    })
  end,
})

tj046__jingyi:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj046__jingyi.name) and #player:getCardIds("e") > 0
  end,
  on_cost = function(self, event, target, player, data)
    return contracted(player) or player.room:askToSkillInvoke(player, {
      skill_name = tj046__jingyi.name,
      prompt = "#tj046__jingyi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "contracted_skills", tj046__jingyi.name)
    room:recastCard(player:getCardIds("e"), player, tj046__jingyi.name)
    if not player.dead and player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = tj046__jingyi.name,
      }
    end
  end,
})

-- AI：濒死时重铸装备并回到 1 体力，总是值得
tj046__jingyi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

-- AI：摸牌后弃两张，先弃手里最不值钱的牌，保留装备区（工巧放进去的牌有效果）
tj046__jingyi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    local hand = table.filter(cards, function(id) return ai.room:getCardArea(id) == Card.PlayerHand end)
    local equip = table.filter(cards, function(id) return ai.room:getCardArea(id) ~= Card.PlayerHand end)
    ai:sortCards(hand, "keep_value")
    table.insertTable(hand, equip)
    return table.slice(hand, 1, data.min_num + 1), 0
  end,
})

return tj046__jingyi
