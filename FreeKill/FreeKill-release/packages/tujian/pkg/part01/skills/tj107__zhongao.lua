-- General: tj107__shiweiyan (势魏延)  Skill: tj107__zhongao (忠傲)
-- adapted from mobile/pkg/mobile_bingshi/skills/zhongao.lua (GPL-3.0)
local tj107__zhongao = fk.CreateSkill {
  name = "tj107__zhongao",
  tags = { Skill.Quest },
  related_skills = { "tj107__kuanggu", "tj107__kunfen" }
}

Fk:loadTranslationTable{
  ["tj107__zhongao"] = "忠傲",
  [":tj107__zhongao"] = "使命技，游戏开始时，你获得技能“狂骨”。成功：当你杀死一名角色后，你升级技能“狂骨”，然后若你于此阶段内：使用的牌数小于因“壮誓”弃置的牌数，你摸一张牌；使用的牌数小于因“壮誓”失去的体力数，你回复1点体力（未受伤则改为摸一张牌）。失败：当你进入濒死状态时，或你选择不执行技能“壮誓”，你失去技能“壮誓”并获得技能“困奋”。",

}

tj107__zhongao:addEffect(fk.GameStart, {
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj107__zhongao.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "tj107__kuanggu")
  end,
})

tj107__zhongao:addEffect(fk.Deathed, {
  audio_index = { 2, 3 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj107__zhongao.name) and data.killer == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj107__zhongao.name
    local room = player.room

    if player.general == "m_shi__weiyan" then
      player.general = "m_shi2__weiyan"
      room:broadcastProperty(player, "general")
    elseif player.deputyGeneral == "m_shi__weiyan" then
      player.deputyGeneral = "m_shi2__weiyan"
      room:broadcastProperty(player, "deputyGeneral")
    end

    room:updateQuestSkillState(player, skillName)
    room:invalidateSkill(player, skillName)
    room:setPlayerMark(player, "tj107__kuanggu_upgrade", 1)
    player:setSkillUseHistory("tj107__kuanggu", 0, Player.HistoryTurn)

    local zhuangshiBuff = player:getTableMark("@tj107__zhuangshi-phase")
    if #zhuangshiBuff > 0 then
      if #zhuangshiBuff > 0 and zhuangshiBuff[1] > 0 then
        player:drawCards(1, skillName)
        if player.dead then return end
      end
      if #zhuangshiBuff > 1 and zhuangshiBuff[2] > 0 then
        if player:isWounded() then
          room:recover{
            who = player,
            num = 1,
            recoverBy = player,
            skillName = skillName,
          }
        else
          player:drawCards(1, skillName)
        end
      end
    end
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.general == "m_shi__weiyan" then
      player.general = "m_shi3__weiyan"
      room:broadcastProperty(player, "general")
    elseif player.deputyGeneral == "m_shi__weiyan" then
      player.deputyGeneral = "m_shi3__weiyan"
      room:broadcastProperty(player, "deputyGeneral")
    end

    room:updateQuestSkillState(player, tj107__zhongao.name, true)
    room:invalidateSkill(player, tj107__zhongao.name)
    room:handleAddLoseSkills(player, "-tj107__zhuangshi|tj107__kunfen")
  end,
}

tj107__zhongao:addEffect(fk.EnterDying, {
  audio_index = { 4, 5 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj107__zhongao.name) and player.hp < 1
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

tj107__zhongao:addEffect(fk.AfterSkillEffect, {
  audio_index = { 4, 5 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj107__zhongao.name) and
      data.skill.name == "tj107__zhuangshi" and (data.skill_data.cost_data or {}).cancelled
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

return tj107__zhongao
