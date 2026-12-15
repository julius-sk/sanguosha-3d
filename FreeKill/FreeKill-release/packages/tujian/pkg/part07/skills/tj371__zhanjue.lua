-- General: 神黄忠 (tj371__shenhuangzhong) / Skill: 斩决 (tj371__zhanjue)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhanjue.lua (FreeKill community package, GPL-3.0)
local zhanjue = fk.CreateSkill {
  name = "tj371__zhanjue",
}

Fk:loadTranslationTable{
  ["tj371__zhanjue"] = "斩决",
  [":tj371__zhanjue"] = "出牌阶段开始时，你可以选择一项：1.摸体力值数张牌，本阶段使用的下张【杀】无距离限制且不能被响应；2.摸已损失体力值数张牌，本阶段下次造成伤害后，回复等量的体力。",

  ["tj371__zhanjue_hp"] = "摸%arg张牌，下一张【杀】无距离限制且不可响应",
  ["tj371__zhanjue_losthp"] = "摸%arg张牌，下一次造成伤害后回复等量体力",
  ["@tj371__zhanjue-phase"] = "斩决",
  ["tj371__zhanjue_aim"] = "强中",
  ["tj371__zhanjue_recover"] = "吸血",

}

zhanjue:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:hasSkill(zhanjue.name)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tj371__zhanjue_hp:::"..player.hp, "tj371__zhanjue_losthp:::"..player:getLostHp(), "Cancel" },
      skill_name = zhanjue.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if event:getCostData(self).choice:startsWith("tj371__zhanjue_hp") then
      room:setPlayerMark(player, "@tj371__zhanjue-phase", "tj371__zhanjue_aim")
      player:drawCards(player.hp, zhanjue.name)
    else
      room:setPlayerMark(player, "@tj371__zhanjue-phase", "tj371__zhanjue_recover")
      if player:isWounded() then
        player:drawCards(player:getLostHp(), zhanjue.name)
      end
    end
  end,
})

zhanjue:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player:getMark("@tj371__zhanjue-phase") == "tj371__zhanjue_aim"
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj371__zhanjue-phase", 0)
    data:setDisresponsive()
  end,
})

zhanjue:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj371__zhanjue-phase") == "tj371__zhanjue_recover"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj371__zhanjue-phase", 0)
    room:recover{
      who = player,
      num = data.damage,
      recoverBy = player,
      skillName = zhanjue.name,
    }
  end,
})

zhanjue:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return player:getMark("@tj371__zhanjue-phase") == "tj371__zhanjue_aim" and skill.trueName == "slash_skill"
  end,
})

-- 没有代价，必选一项：已损失体力不少于当前体力时选“吸血”，否则摸体力值张
zhanjue:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local pick = (player:getLostHp() >= player.hp and player:isWounded()) and "losthp" or "hp"
    local c = table.find(choices, function(s) return s:startsWith("tj371__zhanjue_" .. pick .. ":") end)
    return { c or choices[1] }, 1
  end,
})

return zhanjue
