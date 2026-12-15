-- General: 吴国太 (tj214__wuguotai) / Skill: 补益 (tj214__buyi)
-- adapted from tenyear/pkg/tenyear_ex/skills/buyi.lua (FreeKill community package, GPL-3.0)
local buyi = fk.CreateSkill {
  name = "tj214__buyi",
}

Fk:loadTranslationTable{
  ["tj214__buyi"] = "补益",
  [":tj214__buyi"] = "当一名角色进入濒死状态时，你可以展示其一张手牌，若此牌不为基本牌，其弃置此牌，然后回复1点体力并获得一点护甲。若其因此弃置了最后一张手牌，其摸一张牌。",

  ["#tj214__buyi-invoke"] = "补益：你可以展示 %dest 的一张手牌，若不为基本牌则其弃置之，回复1点体力并获得1点护甲",

}

buyi:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(buyi.name) and not target:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = buyi.name,
      prompt = "#tj214__buyi-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = buyi.name,
    })
    target:showCards(id)
    if target.dead then return end
    local yes = target:getHandcardNum() == 1
    if Fk:getCardById(id).type ~= Card.TypeBasic and table.contains(target:getCardIds("h"), id) and
      not target:prohibitDiscard(id) then
      room:throwCard(id, buyi.name, target, target)
      if target:isWounded() and not target.dead then
        room:recover{
          who = target,
          num = 1,
          recoverBy = player,
          skillName = buyi.name,
        }
      end
      if not target.dead then
        room:changeShield(target, 1)
      end
      if yes and not target.dead then
        target:drawCards(1, buyi.name)
      end
    end
  end,
})

-- AI: rescue friends (myself included) only
buyi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return buyi
