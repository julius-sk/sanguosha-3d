
local jiegua = fk.CreateSkill {
  name = "jiegua",
}

Fk:loadTranslationTable{
  ["jiegua"] = "解卦",
  [":jiegua"] = "每名角色的出牌阶段开始时，其可以摸一张牌，然后进行判定，若结果为黑色/红色，其下一次受到/造成伤害时，此伤害+1。",

  ["#jiegua-invoke"] = "解卦：你可以摸一张牌并判定，若为黑色下次受到伤害+1，若为红色下次造成伤害+1",
  ["@jiegua_black"] = "受到伤害+",
  ["@jiegua_red"] = "造成伤害+",
}

jiegua:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiegua.name) and target.phase == Player.Play and
      not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(target, {
      skill_name = jiegua.name,
      prompt = "#jiegua-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, jiegua.name)
    if target.dead then return end
    local judge = {
      who = target,
      reason = jiegua.name,
      pattern = {
        [".|.|red"] = "good",
        [".|.|black"] = "bad",
        ["else"] = "bad",
      },
    }
    room:judge(judge)
    if judge.card and not target.dead then
      if judge.card.color == Card.Black then
        room:addPlayerMark(target, "@jiegua_black", 1)
      elseif judge.card.color == Card.Red then
        room:addPlayerMark(target, "@jiegua_red", 1)
      end
    end
  end,
})

jiegua:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@jiegua_black") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@jiegua_black"))
    player.room:setPlayerMark(player, "@jiegua_black", 0)
  end,
})

jiegua:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@jiegua_red") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@jiegua_red"))
    player.room:setPlayerMark(player, "@jiegua_red", 0)
  end,
})

return jiegua
