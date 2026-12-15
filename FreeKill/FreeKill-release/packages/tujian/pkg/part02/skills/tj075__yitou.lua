-- General: 谋胡烈 (tj075__mouhulie) / Skill: 倚投 (tj075__yitou)
-- adapted from tenyear/pkg/tenyear_mou/skills/yitou.lua (FreeKill community package, GPL-3.0)
local tj075__yitou = fk.CreateSkill{
  name = "tj075__yitou",
}

Fk:loadTranslationTable{
  ["tj075__yitou"] = "倚投",
  [":tj075__yitou"] = "其他角色的出牌阶段开始时，若其手牌数为全场最多，你可将所有手牌交给该角色，当其本回合造成伤害后，你可以摸一张牌。",

  ["#tj075__yitou-invoke"] = "倚投：你可以将所有手牌交给 %dest，其造成伤害后你摸一张牌",

}

tj075__yitou:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj075__yitou.name) and target ~= player and target.phase == Player.Play and
      not player:isKongcheng() and not target.dead and
      table.every(player.room.alive_players, function (p)
        return target:getHandcardNum() >= p:getHandcardNum()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj075__yitou.name,
      prompt = "#tj075__yitou-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "tj075__yitou-turn", target.id)
    room:obtainCard(target, player:getCardIds("h"), false, fk.ReasonGive, player, tj075__yitou.name)
  end,
})

tj075__yitou:addEffect(fk.Damage, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and target and table.contains(player:getTableMark("tj075__yitou-turn"), target.id)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj075__yitou.name)
  end,
})

-- AI：只把手牌交给队友，且自己手牌不多（≤3）、体力不危（≥2）时才交；队友造成伤害后摸牌总是要。
tj075__yitou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not (prompt and prompt:startsWith("#tj075__yitou-invoke")) then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    return to ~= nil and ai:isFriend(to) and ai.player:getHandcardNum() <= 3 and ai.player.hp >= 2
  end,
})

return tj075__yitou
