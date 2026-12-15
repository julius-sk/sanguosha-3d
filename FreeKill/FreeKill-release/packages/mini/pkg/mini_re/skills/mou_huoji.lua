
local huoji = fk.CreateSkill({
  name = "mini_mou__huoji",
  tags = { Skill.Quest },
  related_skills = { "mini_mou__guanxing", "mini_mou__kongcheng" },
})

Fk:loadTranslationTable{
  ["mini_mou__huoji"] = "火计",
  [":mini_mou__huoji"] = "使命技，你造成非属性伤害时，改为火焰伤害。出牌阶段限一次，你可以对一名其他角色造成1点火焰伤害。<br>"..
  "⬤　成功：回合开始时，若你本局游戏对其他角色造成过至少X点火焰伤害（X为本局游戏人数），你失去〖火计〗〖看破〗，获得〖观星〗〖空城〗。<br>"..
  "⬤　失败：当你进入濒死状态时，使命失败。",

  ["#mini_mou__huoji"] = "火计：对一名角色造成1点火焰伤害",
  ["@mini_mou__huoji"] = "火计",

  ["$mini_mou__huoji1"] = "以博望为炉，燃退敌之火。",
  ["$mini_mou__huoji2"] = "等的，就是此刻！",
  ["$mini_mou__huoji3"] = "大势已是如此，天火亦难助之。",
}

huoji:addEffect("active", {
  anim_type = "offensive",
  audio_index = { 1, 2 },
  prompt = "#mini_mou__huoji",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = huoji.name
    local player = effect.from
    local target = effect.tos[1]
    room:damage{
      from = player,
      to = target,
      damage = 1,
      damageType = fk.FireDamage,
      skillName = skillName,
    }
  end,
})

huoji:addEffect(fk.PreDamage, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoji.name) and data.damageType == fk.NormalDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.FireDamage
  end,
})

huoji:addEffect(fk.TurnStart, {
  anim_type = "special",
  audio_index = {1, 2},
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(huoji.name) and
      not player:getQuestSkillState(huoji.name) and
      player:getMark("@mini_mou__huoji") >= #player.room.players
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = huoji.name
    local room = player.room
    room:updateQuestSkillState(player, skillName, false)
    room:handleAddLoseSkills(player, "-mini_mou__huoji|-mini_mou__kanpo|mini_mou__guanxing|mini_mou__kongcheng", nil, true, false)
    if player.general == "mini_mou__wolong" then
      room:setPlayerProperty(player, "general", "mini_mou__zhugeliang")
    elseif player.deputyGeneral == "mini_mou__wolong" then
      room:setPlayerProperty(player, "deputyGeneral", "mini_mou__zhugeliang")
    end
    room:invalidateSkill(player, skillName)
  end,
})

huoji:addEffect(fk.EnterDying, {
  anim_type = "negative",
  audio_index = 3,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoji.name) and not player:getQuestSkillState(huoji.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = huoji.name
    local room = player.room
    room:updateQuestSkillState(player, skillName, true)
    room:setPlayerMark(player, skillName, 0)
    room:invalidateSkill(player, skillName)
  end,
})

huoji:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return
      target == player and
      player:hasSkill(huoji.name) and
      not player:getQuestSkillState(huoji.name) and
      data.damageType == fk.FireDamage
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini_mou__huoji", data.damage)
  end,
})

huoji:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@mini_mou__huoji", 0)
end)

return huoji
