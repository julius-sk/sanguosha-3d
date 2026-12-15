-- General: tj263__sunba (孙霸)  Skill: 觊嫡
-- adapted from tenyear/pkg/tenyear_huicui/skills/jidi.lua (contract-tag handling follows sxrm/pkg/rage/skills/dancui.lua)

local jidi = fk.CreateSkill {
  name = "tj263__jidi",
  tags = { Skill.Contract },
}

Fk:loadTranslationTable{
  ["tj263__jidi"] = "觊嫡",
  [":tj263__jidi"] = "契定技，当你受到其他角色造成的伤害时，若其体力值/手牌数大于你，你可令其失去1点体力/随机弃置两张牌。",

  ["#tj263__jidi-invoke"] = "觊嫡：是否令 %dest 执行“觊嫡”的效果（体力值大于你：失去1点体力；手牌数大于你：随机弃置两张牌）？",
}

jidi:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jidi.name) and data.from and data.from ~= player and
      not data.from.dead and
      (data.from.hp > player.hp or data.from:getHandcardNum() > player:getHandcardNum())
  end,
  on_cost = function(self, event, target, player, data)
    -- contract skill: optional until invoked once, compulsory afterwards
    if table.contains(player:getTableMark("contracted_skills"), jidi.name) or
      player.room:askToSkillInvoke(player, {
        skill_name = jidi.name,
        prompt = "#tj263__jidi-invoke::" .. data.from.id,
      }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "contracted_skills", jidi.name)
    local from = data.from
    local lose = from.hp > player.hp
    local discard = from:getHandcardNum() > player:getHandcardNum()
    if lose then
      room:loseHp(from, 1, jidi.name)
    end
    if discard and not from.dead then
      local cards = table.filter(from:getCardIds("he"), function(id)
        return not from:prohibitDiscard(id)
      end)
      if #cards > 0 then
        room:throwCard(room:tableRandomPick(cards, math.min(2, #cards)), jidi.name, from, from)
      end
    end
  end,
})

-- AI：伤害来源是敌人才发动（发动后变为锁定，以后对谁都生效）。
jidi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
    local from = id and ai.room:getPlayerById(id)
    return from and ai:isEnemy(from) or false
  end,
})

return jidi
