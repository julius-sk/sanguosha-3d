-- General: tj146__guansuo (关索)  Skill: tj146__zhengnan (征南)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhengnan.lua (GPL-3.0)
local zhengnan = fk.CreateSkill {
  name = "tj146__zhengnan",
  related_skills = { "tj146__wusheng", "tj146__dangxian", "tj146__zhiman" },
  ["#tj146__zhengnan-choice"] = "征南：选择获得的技能",
}

Fk:loadTranslationTable{
  ["tj146__zhengnan"] = "征南",
  [":tj146__zhengnan"] = "每名角色限一次，当一名角色进入濒死状态时，你可以回复1点体力，然后摸一张牌并选择获得下列技能中的一个：“武圣”、“当先”和“制蛮”（若技能都已获得改为摸三张牌），若自己濒死，则回复体力和摸牌数+1。",

  ["#tj146__zhengnan-choice"] = "征南：选择获得的技能",
}

zhengnan:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhengnan.name) and not table.contains(player:getTableMark(zhengnan.name), target.id)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, zhengnan.name, target.id)
    -- +1 recover and +1 draw when the dying player is yourself
    local extra = (target == player) and 1 or 0
    if player:isWounded() then
      room:recover{
        who = player,
        num = math.min(1 + extra, player:getLostHp()),
        recoverBy = player,
        skillName = zhengnan.name,
      }
      if player.dead then return end
    end
    local choices = {"tj146__wusheng", "tj146__dangxian", "tj146__zhiman"}
    for i = 3, 1, -1 do
      if player:hasSkill(choices[i], true) then
        table.removeOne(choices, choices[i])
      end
    end
    if #choices > 0 then
      player:drawCards(1 + extra, zhengnan.name)
      if player.dead then return end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = zhengnan.name,
        prompt = "#tj146__zhengnan-choice",
        detailed = true,
      })
      if choice == nil or not table.contains(choices, choice) then choice = choices[1] end
      room:handleAddLoseSkills(player, choice)
    else
      player:drawCards(3 + extra, zhengnan.name)
    end
  end,
})

-- AI: recover + draw + a skill is pure gain; prefer 当先 (extra play phase) > 武圣 > 制蛮
zhengnan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
zhengnan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs({ "tj146__dangxian", "tj146__wusheng", "tj146__zhiman" }) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return zhengnan
