-- General: tj025__zhangchunhua (张春华)  Skill: tj025__jueqing (绝情)
-- adapted from yj/yj2011/skills/jueqing.lua and tenyear/tenyear_ex/skills/jueqing.lua
local jueqing = fk.CreateSkill{
  name = "tj025__jueqing",
}

Fk:loadTranslationTable{
  ["tj025__jueqing"] = "绝情",
  [":tj025__jueqing"] = "当你即将造成伤害时，你可以失去等量体力，令此伤害翻倍。你即将造成的伤害视为失去体力。",

  ["#tj025__jueqing-invoke"] = "绝情：是否失去%arg点体力，令对 %dest 造成的伤害翻倍？",
}

jueqing:addEffect(fk.PreDamage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jueqing.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = jueqing.name,
      prompt = "#tj025__jueqing-invoke::" .. data.to.id .. ":" .. data.damage,
    }) then
      local n = data.damage
      room:loseHp(player, n, jueqing.name)
      data:changeDamage(n)
    end
    -- the damage is always treated as hp loss
    data:preventDamage()
    if not data.to.dead then
      room:loseHp(data.to, data.damage, jueqing.name)
    end
  end,
})

-- 翻倍：只对敌人；自己失去后至少剩1体力；目标本来就扛不住这下时不白掏血；
-- 自己会掉到1体力时，只在翻倍能直接打进濒死才用
jueqing:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")  -- "#tj025__jueqing-invoke::id:n"
    local to, n = ai.room:getPlayerById(tonumber(parts[3])), tonumber(parts[4]) or 1
    if not to or not ai:isEnemy(to) then return false end
    local hp = ai.player.hp
    if hp <= n or to.hp <= n then return false end
    return hp - n >= 2 or to.hp <= 2 * n
  end,
})

return jueqing
