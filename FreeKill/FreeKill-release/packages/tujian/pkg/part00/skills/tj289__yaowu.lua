-- General: 魔华雄 (tj289__mohuaxiong)
-- Skill: 耀武 (tj289__yaowu)
-- adapted from ol/pkg/ol_ex/skills/yaowu.lua (GPL-3.0)
local yaowu = fk.CreateSkill{
  name = "tj289__yaowu",
  tags = { Skill.Compulsory },
  related_skills = { "tj289__kuangfu" },
}

Fk:loadTranslationTable{
  ["tj289__yaowu"] = "耀武",
  [":tj289__yaowu"] = "锁定技，当你受到伤害时，若对你造成伤害的牌为红色，你令伤害来源摸一张牌或回复一点体力；否则你摸一张牌。受到过你三次及以上伤害的角色其下个回合内所有非锁定技替换为“狂斧”然后重置此伤害累计。",

  ["@tj289__yaowu"] = "耀武",
  ["@@tj289__yaowu-turn"] = "耀武 狂斧",
  ["#tj289__yaowu-choice"] = "耀武：请选择摸一张牌或回复1点体力",
}

yaowu:addEffect(fk.DamageInflicted, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yaowu.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(yaowu.name)
    if data.card and data.card.color == Card.Red then
      room:notifySkillInvoked(player, yaowu.name, "negative")
      local from = data.from
      if not from or from.dead then return end
      local choices = { "draw1" }
      if from:isWounded() then
        table.insert(choices, "recover")
      end
      local choice = room:askToChoice(from, {
        choices = choices,
        skill_name = yaowu.name,
        prompt = "#tj289__yaowu-choice",
      })
      if choice == "recover" then
        room:recover{
          who = from,
          num = 1,
          recoverBy = player,
          skillName = yaowu.name,
        }
      else
        from:drawCards(1, yaowu.name)
      end
    else
      room:notifySkillInvoked(player, yaowu.name, "masochism")
      player:drawCards(1, yaowu.name)
    end
  end,
})

-- count the times each character has been damaged by you
yaowu:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(yaowu.name, true) and data.to ~= player and not data.to.dead
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(data.to, "@tj289__yaowu", 1)
  end,
})

-- a character damaged three or more times: during their next turn all their non-compulsory skills are replaced by 狂斧
yaowu:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yaowu.name) and target ~= player and not target.dead and
      target:getMark("@tj289__yaowu") >= 3
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(target, "@tj289__yaowu", 0)
    room:setPlayerMark(target, "@@tj289__yaowu-turn", 1)
    if Fk.skills["tj289__kuangfu"] and not target:hasSkill("tj289__kuangfu", true) then
      room:handleAddLoseSkills(target, "tj289__kuangfu")
      local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
      if turn_event then
        turn_event:addCleaner(function()
          room:handleAddLoseSkills(target, "-tj289__kuangfu")
        end)
      end
    end
  end,
})

yaowu:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    return from:getMark("@@tj289__yaowu-turn") > 0 and
      not skill:hasTag(Skill.Compulsory) and skill:isPlayerSkill(from) and
      skill:getSkeleton() ~= nil and skill:getSkeleton().name ~= "tj289__kuangfu"
  end,
})

-- AI（伤害来源的选择）：能回血就回血，否则摸牌。
yaowu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if table.contains(ai.data[1], "recover") then return { "recover" }, 1 end
    return { ai.data[1][1] }, 1
  end,
})

return yaowu
