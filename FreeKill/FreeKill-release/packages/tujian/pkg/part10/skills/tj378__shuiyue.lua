-- General: 袁姬 (tj378__yuanji) / Skill: 水月 (tj378__shuiyue)
-- adapted from tenyear/pkg/tenyear_huicui/skills/fangdu.lua (GPL-3.0)
local tj378__shuiyue = fk.CreateSkill {
  name = "tj378__shuiyue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj378__shuiyue"] = "水月",
  ["#tj378__shuiyue-draw"] = "水月：你的体力值变化了，是否摸一张牌？",
  [":tj378__shuiyue"] = "锁定技，你每回合第一次受到普通/属性伤害后，你回复1点体力/随机获得伤害来源的一张手牌。当你的体力值变化后，你可以摸一张牌。",

}

tj378__shuiyue:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj378__shuiyue.name) then
      local room = player.room
      if data.damageType == fk.NormalDamage then
        if not player:isWounded() then return end
      else
        if data.from == nil or data.from == player or data.from:isKongcheng() then return end
      end
      local damage_events = room.logic:getActualDamageEvents(1, function (e)
        local damage = e.data
        if damage.to == player then
          if data.damageType == fk.NormalDamage then
            return damage.damageType == fk.NormalDamage
          else
            return damage.damageType ~= fk.NormalDamage
          end
        end
      end, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_cost = function (self, event, target, player, data)
    if data.damageType == fk.NormalDamage then
      event:setCostData(self, nil)
    else
      event:setCostData(self, {tos = {data.from}})
    end
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.damageType == fk.NormalDamage then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj378__shuiyue.name,
      }
    else
      room:obtainCard(player, room:tableRandomPick(data.from:getCardIds("h")), false, fk.ReasonPrey, player, tj378__shuiyue.name)
    end
  end
})

-- 当你的体力值变化后，你可以摸一张牌
tj378__shuiyue:addEffect(fk.HpChanged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj378__shuiyue.name) and data.num ~= 0 and not player.dead
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = tj378__shuiyue.name, prompt = "#tj378__shuiyue-draw" })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj378__shuiyue.name)
  end,
})

-- AI：体力变化后摸一张牌，纯收益。
tj378__shuiyue:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj378__shuiyue
