-- General: tj181__cuizhi (崔芷)  Skill: tj181__juexun (绝殉)
-- adapted from tenyear/tenyear_huicui/skills/juexun.lua
local juexun = fk.CreateSkill{
  name = "tj181__juexun",
}

Fk:loadTranslationTable{
  ["tj181__juexun"] = "绝殉",
  [":tj181__juexun"] = "每回合限一次，当你失去手牌后，若你的手牌数不为全场最多，你可以重置“燃缕”，然后可以对自己造成1点火焰伤害，处于连环状态的其他角色受到属性伤害时，若你的体力值不为全场最多，你令此伤害+1。",

  ["#tj181__juexun-invoke"] = "绝殉：你可以重置“燃缕”",
  ["#tj181__juexun-damage"] = "绝殉：你可以对自己造成1点火焰伤害",

}

juexun:addEffect(fk.AfterCardsMove, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(juexun.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      table.find(player.room.alive_players, function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = juexun.name,
      prompt = "#tj181__juexun-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj181__ranlv", 0)
    if room:askToSkillInvoke(player, {
      skill_name = juexun.name,
      prompt = "#tj181__juexun-damage",
    }) then
      room:damage{
        from = player,
        to = player,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = juexun.name,
      }
    end
  end,
})

-- standing effect: chained other players take +1 elemental damage while your hp is not the highest
juexun:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(juexun.name) and target ~= player and target.chained and
      data.damageType ~= fk.NormalDamage and
      table.find(player.room.alive_players, function(p)
        return p.hp > player.hp
      end)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

-- AI (batch3): always reset 燃缕; self fire damage only when chained, hp >= 3 and more chained enemies than friends.
juexun:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if ai.data[2] ~= "#tj181__juexun-damage" then return true end
    local p = ai.player
    if not p.chained or p.hp < 3 then return false end
    local e, f = 0, 0
    for _, q in ipairs(ai.room:getOtherPlayers(p, false)) do
      if q.chained then
        if ai:isEnemy(q) then e = e + 1 else f = f + 1 end
      end
    end
    return e > f
  end,
})

return juexun
