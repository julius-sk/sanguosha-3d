-- General: tj299__mouliubiao (谋刘表)  Skill: 踞荆
-- adapted from ol/pkg/ol_exyj/skills/zongshi.lua 的防止伤害部分 (FreeKill community package, GPL-3.0)
-- 与官方的差别：不是锁定效果（「你可以」）；须区域内有牌。

local jujing = fk.CreateSkill {
  name = "tj299__jujing",
}

Fk:loadTranslationTable{
  ["tj299__jujing"] = "踞荆",
  [":tj299__jujing"] = "每个势力限一次，当其他角色对你造成伤害时，若你的区域内有牌你可以防止此伤害并令其获得你区域内的一张牌。",

  ["#tj299__jujing-invoke"] = "踞荆：是否防止 %dest 对你造成的伤害，令其获得你区域内的一张牌？（%arg势力限一次）",
  ["@tj299__jujing"] = "踞荆",
}

jujing:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jujing.name) and data.from and data.from ~= player and
      not player:isAllNude() and
      not table.contains(player:getTableMark("@tj299__jujing"), data.from.kingdom)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jujing.name,
      prompt = "#tj299__jujing-invoke::" .. data.from.id .. ":" .. data.from.kingdom,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:addTableMark(player, "@tj299__jujing", data.from.kingdom)
    if not data.from.dead and not player:isAllNude() then
      local card = room:askToChooseCard(data.from, {
        target = player,
        flag = "hej",
        skill_name = jujing.name,
      })
      room:moveCardTo(card, Card.PlayerHand, data.from, fk.ReasonPrey, jujing.name, nil, false, data.from)
    end
  end,
})

-- AI：一张牌换防止一次伤害，总是划算（每个势力只能一次，不挑时机）。
jujing:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

jujing:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@tj299__jujing", 0)
end)

return jujing
