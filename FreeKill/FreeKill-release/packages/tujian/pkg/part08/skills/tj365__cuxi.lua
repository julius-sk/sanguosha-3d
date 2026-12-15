-- General: 神张辽 (tj365__shenzhangliao)
-- Skill: 猝袭 (tj365__cuxi)
-- adapted from tenyear/pkg/tenyear_sp/skills/cuxi.lua

local tj365__cuxi = fk.CreateSkill {
  name = "tj365__cuxi",
}

Fk:loadTranslationTable {
  ["tj365__cuxi"] = "猝袭",
  [":tj365__cuxi"] = "其他角色的回合开始时，你可以弃置一张牌，令其选择一项：1.跳过本回合的下个摸牌阶段并令你摸两张牌；2.受到你造成的1点雷电伤害。",

  ["#tj365__cuxi-invoke"] = "猝袭：你可以弃置一张牌，令 %dest 选择一项",
  ["tj365__cuxi_skip"] = "跳过摸牌阶段并令%src摸两张牌",
  ["tj365__cuxi_damage"] = "%src对你造成1点雷电伤害",

}

tj365__cuxi:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tj365__cuxi.name) and
      not target.dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj365__cuxi.name,
      prompt = "#tj365__cuxi-invoke::"..target.id,
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { tos = { target }, cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj365__cuxi.name, player, player)
    if target.dead then return end
    local choices = { "tj365__cuxi_skip:" .. player.id, "tj365__cuxi_damage:" .. player.id }

    local choice = room:askToChoice(target, {
      skill_name = tj365__cuxi.name,
      choices = choices,
    })
    if choice:startsWith("tj365__cuxi_skip") then
      target:skip(Player.Draw)
      if not player.dead then
        player:drawCards(2, tj365__cuxi.name)
      end
    else
      room:damage{
        from = player,
        to = target,
        damage = 1,
        damageType = fk.ThunderDamage,
        skillName = tj365__cuxi.name,
      }
    end
  end,
})

--[[
tj365__cuxi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local available_cards = ai:getEnabledCards()
    ai:sortCards(available_cards, "keep_value")
    local benefit = ai:getBenefitOfEvents(function(logic)
      logic:throwCard(available_cards[1], self.skill_name, ai.player, ai.player)
      logic:damage({
        from = ai.player,
        to = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[2])),
        damage = 1,
        skillName = ai.data[1],
      })
    end)
    if benefit >= 0 then
      return { available_cards[1] }, benefit
    end
  end,
})]]

return tj365__cuxi
