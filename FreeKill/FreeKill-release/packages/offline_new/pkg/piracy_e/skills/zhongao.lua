
local zhongao = fk.CreateSkill {
  name = "ofl__zhongao",
  tags = { Skill.Quest },
  related_skills = { "ol_ex__kuanggu", "guli" }
}

Fk:loadTranslationTable{
  ["ofl__zhongao"] = "忠傲",
  [":ofl__zhongao"] = "使命技，游戏开始时，你获得〖狂骨〗。<br>" ..
  "⬤　成功：你杀死一名角色后，你可以回复体力至体力上限，并摸等量的牌。"..
  "使命成功后，若你杀死一名角色，你于当前阶段后执行一个额外的出牌阶段（每回合限一次）。<br>" ..
  "⬤　失败：当你进入濒死状态时，你将体力值回复至1点，并获得〖孤厉〗。",

  ["#ofl__zhongao-invoke"] = "忠傲：是否回复体力至体力上限并摸等量的牌？",

  ["$ofl__zhongao1"] = "此生但逢明主，必跨万难相随！",
  ["$ofl__zhongao2"] = "且依将令退军，来日再复长安。",
  ["$ofl__zhongao3"] = "殿军有延相护，诸君且速前行！",
  ["$ofl__zhongao4"] = "先帝殊遇难偿，虽胜更应奋命！",
  ["$ofl__zhongao5"] = "乘此大胜破敌，先帝之望成矣！",
}

zhongao:addEffect(fk.GameStart, {
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhongao.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "ol_ex__kuanggu")
  end,
})

zhongao:addEffect(fk.Deathed, {
  audio_index = { 4, 5 },
  can_trigger = function(self, event, target, player, data)
    if data.killer == player and not player.dead then
      if player:hasSkill(zhongao.name) then
        return true
      elseif player:getQuestSkillState(zhongao.name) == "succeed" and
        player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
        return player.room.logic:getCurrentEvent():findParent(GameEvent.Phase)
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(zhongao.name) then
      room:updateQuestSkillState(player, zhongao.name)
      room:invalidateSkill(player, zhongao.name)
      if player:isWounded() and
        room:askToSkillInvoke(player, {
          skill_name = zhongao.name,
          prompt = "#ofl__zhongao-invoke",
        }) then
        local n = player.maxHp - player.hp
        room:recover{
          who = player,
          num = n,
          recoverBy = player,
          skillName = zhongao.name,
        }
        if not player.dead then
          player:drawCards(n, zhongao.name)
        end
      end
    else
      player:gainAnExtraPhase(Player.Play, zhongao.name, true)
    end
  end,
})

zhongao:addEffect(fk.EnterDying, {
  audio_index = { 2, 3 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhongao.name) and player.hp < 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:updateQuestSkillState(player, zhongao.name, true)
    room:invalidateSkill(player, zhongao.name)
    room:recover{
      who = player,
      num = 1 - player.hp,
      recoverBy = player,
      skillName = zhongao.name,
    }
    if not player.dead then
      room:handleAddLoseSkills(player, "guli")
    end
  end,
})

return zhongao
