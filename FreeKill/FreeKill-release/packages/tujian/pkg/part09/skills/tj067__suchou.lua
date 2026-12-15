-- General: 庞会 (tj067__panghui) / Skill: 夙仇
-- adapted from tenyear/pkg/tenyear_huicui/skills/suchou.lua
local suchou = fk.CreateSkill {
  name = "tj067__suchou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj067__suchou"] = "夙仇",
  [":tj067__suchou"] = "锁定技，出牌阶段开始时，选择一项：1.失去1点体力或体力上限，然后此阶段你使用牌无法被响应；2.失去此技能。",

  ["tj067__suchou_lose"] = "失去此技能",
  ["@@tj067__suchou-phase"] = "夙仇",

}

suchou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suchou.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = {"loseHp", "loseMaxHp", "tj067__suchou_lose"},
      skill_name = suchou.name,
    })
    if choice == "tj067__suchou_lose" then
      room:handleAddLoseSkills(player, "-tj067__suchou")
      return
    end
    if choice == "loseMaxHp" then
      room:changeMaxHp(player, -1)
    else
      room:loseHp(player, 1, suchou.name)
    end
    if player.dead then return end
    room:setPlayerMark(player, "@@tj067__suchou-phase", 1)
  end,
})

suchou:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj067__suchou-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

-- AI（锁定技内部选项，引擎默认选第一项「失去体力」）：受伤时减空着的体力上限最划算；
-- 满血且体力 >= 3、手里有进攻牌时失去 1 点体力换强命；否则失去此技能
suchou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local p = ai.player
    if p.maxHp > p.hp and p.maxHp > 1 then return { "loseMaxHp" }, 1 end
    local attack = #table.filter(p:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" or c.trueName == "duel" or c.trueName == "savage_assault" or
        c.trueName == "archery_attack" or c.trueName == "fire_attack"
    end)
    if p.hp >= 3 and attack >= 1 then return { "loseHp" }, 1 end
    return { "tj067__suchou_lose" }, 1
  end,
})

return suchou
