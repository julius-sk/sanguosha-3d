-- General: tj200__weisunce (威孙策)  Skill: tj200__weijing (威靖)
-- adapted from tenyear/tenyear_wei/skills/weijings.lua
local weijing = fk.CreateSkill {
  name = "tj200__weijing",
}

Fk:loadTranslationTable{
  ["tj200__weijing"] = "威靖",
  [":tj200__weijing"] = "其他吴势力角色的回合开始时，你可以选择一项：1.对其造成1点伤害；2.令其交给你一张牌，然后其可以发动“猘锋”。",

  ["#tj200__weijing-invoke"] = "威靖：你可以选择一项令 %dest 执行",
  ["tj200__weijing_damage"] = "受到你造成的1点伤害",
  ["tj200__weijing_give"] = "交给你一张牌，然后其可发动一次对应条件的“猘锋”",
  ["#tj200__weijing-give"] = "威靖：请交给 %src 一张牌，然后你可发动一次对应条件的“猘锋”",

}

weijing:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target ~= player and target.kingdom == "wu" and target:isAlive() and player:hasSkill(weijing.name)
  end,
  on_cost = function(self, event, target, player, data)
    local choices = { "tj200__weijing_damage", "tj200__weijing_give", "Cancel" }
    if target:isNude() then
      table.remove(choices, 2)
    end
    local choice = player.room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = weijing.name,
        prompt = "#tj200__weijing-invoke::" .. target.id,
        all_choices = { "tj200__weijing_damage", "tj200__weijing_give", "Cancel" }
      }
    )

    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = weijing.name
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj200__weijing_damage" then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = skillName,
      }
    else
      if target:isNude() then
        return false
      end

      local id = room:askToCards(
        target,
        {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = skillName,
          prompt = "#tj200__weijing-give:" .. player.id,
          cancelable = false,
        }
      )

      room:obtainCard(player, id, false, fk.ReasonGive, player, skillName)

      if target:isAlive() then
        local prompt = "#tj200__zhifeng-analeptic"
        local handcardNum = target:getHandcardNum()
        if handcardNum == target.hp then
          prompt = "#tj200__zhifeng-duel"
        elseif handcardNum < target.hp then
          prompt = "#tj200__zhifeng-slash"
        end
        local success, dat = room:askToUseActiveSkill(
          target,
          {
            skill_name = "tj200__zhifeng",
            prompt = prompt,
          }
        )

        if success and dat and dat.cards then
          local card = Fk.skills["tj200__zhifeng"]:viewAs(target, dat.cards)
          if not card then
            return false
          end

          local use = {
            from = target,
            tos = dat.targets,
            card = card,
          }
          Fk.skills["tj200__zhifeng"]:beforeUse(target, use)

          room:useCard(use)

          Fk.skills["tj200__zhifeng"]:afterUse(target, use)
        end
      end
    end
  end,
})

-- AI (batch3): damage enemies; let a friend with >= 3 cards give a card and use 猘锋; otherwise cancel.
weijing:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3] or "") or -1)
    if to and ai:isEnemy(to) and table.contains(choices, "tj200__weijing_damage") then
      return { "tj200__weijing_damage" }, 1
    end
    if to and ai:isFriend(to) and table.contains(choices, "tj200__weijing_give") and #to:getCardIds("he") >= 3 then
      return { "tj200__weijing_give" }, 1
    end
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[#choices] }, 0
  end,
})

return weijing
