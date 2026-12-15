-- General: tj004__mouxiahoudun (谋夏侯惇)  Skill: tj004__ganglie (刚烈)
-- adapted from standard_ex/general/skills/ganglie.lua
local U = require "packages.utility.utility"

local ganglie = fk.CreateSkill{
  name = "tj004__ganglie",
}

Fk:loadTranslationTable{
  ["tj004__ganglie"] = "刚烈",
  [":tj004__ganglie"] = "当你受到 1 点伤害后，你可以进行判定，若结果为: ① 红色，你选择对伤害来源造成 1 点伤害或令其失去一点体力 ② 黑色，你用其区域内两张牌蓄谋，并将其横置。",

  ["#tj004__ganglie-invoke"] = "刚烈：你可以进行判定，若为红色，对 %dest 造成伤害或令其失去体力；若为黑色，用其两张牌蓄谋并横置其",
  ["tj004__ganglie_damage"] = "对其造成1点伤害",
  ["tj004__ganglie_losehp"] = "令其失去1点体力",
  ["#tj004__ganglie-premeditate"] = "刚烈：选择 %dest 区域内两张牌蓄谋",
}

ganglie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if data.from and not data.from.dead then
      if room:askToSkillInvoke(player, {
        skill_name = ganglie.name,
        prompt = "#tj004__ganglie-invoke::" .. data.from.id,
      }) then
        event:setCostData(self, { tos = { data.from } })
        return true
      end
    else
      return room:askToSkillInvoke(player, {
        skill_name = ganglie.name,
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = ganglie.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    local from = data.from
    if not from or from.dead or judge.card == nil or player.dead then return end
    if judge.card.color == Card.Red then
      local choice = room:askToChoice(player, {
        choices = { "tj004__ganglie_damage", "tj004__ganglie_losehp" },
        skill_name = ganglie.name,
      })
      if choice == "tj004__ganglie_damage" then
        room:damage{
          from = player,
          to = from,
          damage = 1,
          skillName = ganglie.name,
        }
      else
        room:loseHp(from, 1, ganglie.name)
      end
    elseif judge.card.color == Card.Black then
      if not from:isAllNude() then
        local cards
        if from == player then
          cards = room:askToCards(player, {
            min_num = math.min(2, #player:getCardIds("he")),
            max_num = 2,
            include_equip = true,
            skill_name = ganglie.name,
            cancelable = false,
            prompt = "#tj004__ganglie-premeditate::" .. from.id,
          })
        else
          cards = room:askToChooseCards(player, {
            target = from,
            min = math.min(2, #from:getCardIds("hej")),
            max = 2,
            flag = "hej",
            skill_name = ganglie.name,
            prompt = "#tj004__ganglie-premeditate::" .. from.id,
          })
        end
        for _, id in ipairs(cards) do
          if player.dead or player:isJudgeAreaSealed() then break end
          U.premeditate(player, id, ganglie.name, player)
        end
      end
      if not from.dead and not from.chained then
        from:setChainState(true)
      end
    end
  end,
})

-- AI: strike back only at an enemy source (both judge results hurt the source)
ganglie:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
    local from = id and ai.room:getPlayerById(id)
    return from ~= nil and ai:isEnemy(from)
  end,
})
-- red result: whichever of damage / hp loss the simulation rates higher
ganglie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    local from = e and e.data.from
    if not from then return { "tj004__ganglie_losehp" }, 1 end
    local dmg = ai:getBenefitOfEvents(function(logic)
      logic:damage { from = ai.player, to = from, damage = 1, skillName = self.skill_name }
    end)
    local lose = ai:getBenefitOfEvents(function(logic)
      logic:loseHp(from, 1, self.skill_name)
    end)
    if dmg > lose then return { "tj004__ganglie_damage" }, dmg end
    return { "tj004__ganglie_losehp" }, lose
  end,
})

return ganglie
