local ercai = fk.CreateSkill {
  name = "ercai",
  tags = { Skill.Ambition },
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryRound] = 1,
      }
    end
    return ret
  end,
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

Fk:loadTranslationTable{
  ["ercai"] = "貳材",
  [":ercai"] = "<a href='AmbitionSkill'>移志技</a>，每轮每名角色限一次，你使用的牌，<br>" ..
  "昔：令体力值小于你的角色回复体力时，此回复值+1；<br>" ..
  "今：对手牌数小于你的角色造成伤害时，此伤害值+1。<br>" ..
  "你使用牌结算结束后，若你手牌中没有游戏开始时或上次移志时拥有的手牌，" ..
  "你可以令〖济时〗增加一个基本牌牌名，然后摸两张牌并移志（不受次数限制）。",

  [miniUtil.getAmbitionMarkFullName(ercai.name)] = "贰材",
  ["@@ercai-inhand"] = "貳材",
  ["#ercai-add"] = "貳材：你可以为“济时”增加其中一个牌名",

  ["$ercai1"] = "操堪为将军之材，愿为汉室征西伐乱！",
  ["$ercai2"] = "操兴举义兵，讨贼立功，此生誓为汉家栋梁！",
}

ercai:addEffect(fk.PreHpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(ercai.name) and
      data.card and target.hp < player.hp and
      miniUtil.getAmbitionSkillState(player, ercai.name) == miniUtil.AmbitionPast and
      ercai:withinBranchTimesLimit(player, tostring(target.id), Player.HistoryRound) then
      local effectEvent = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if effectEvent then
        local effect = effectEvent.data
        return effect.from == player and effect.card == data.card
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target }, history_branch = tostring(target.id) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:changeRecover(1)
  end,
})

ercai:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(ercai.name) and
      data.card and data.to:getHandcardNum() < player:getHandcardNum() and
      miniUtil.getAmbitionSkillState(player, ercai.name) == miniUtil.AmbitionNow and
      ercai:withinBranchTimesLimit(player, tostring(data.to.id), Player.HistoryRound) then
      local effectEvent = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if effectEvent then
        local effect = effectEvent.data
        return effect.from == player and effect.card == data.card
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to }, history_branch = tostring(data.to.id) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

ercai:addEffect(fk.GameStart, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(ercai.name, true) and not player:isKongcheng()
  end,
  on_refresh = function(self, event, target, player, data)
    table.forEach(player:getCardIds("h"), function(id)
      player.room:setCardMark(Fk:getCardById(id), "@@ercai-inhand", 1)
    end)
  end,
})

ercai:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(ercai.name) and
      player:hasSkill("jishic", true) and
      not table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark("@@ercai-inhand") > 0
      end) and
      table.find(Fk:getAllCardNames("b", true), function(name)
        return not table.contains(player:getTableMark("@$jishic"), name)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local choices = table.filter(Fk:getAllCardNames("b", true), function(name)
      return not table.contains(player:getTableMark("@$jishic"), name)
    end)
    local choice = player.room:askToChoice(player,{
      choices = choices,
      skill_name = ercai.name,
      prompt = "#ercai-add",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "@$jishic", event:getCostData(self).choice)
    player:drawCards(2, ercai.name)

    if player:isAlive() then
      miniUtil.changeAmbition(player, ercai.name, true)
      room:setPlayerMark(player, "ercai_record-round", 0)
      if miniUtil.getAmbitionSkillState(player, ercai.name) == miniUtil.AmbitionPast then
        if player.general == "miniamb2__caocao" then
          player.general = "miniamb__caocao"
          room:broadcastProperty(player, "general")
        elseif player.deputyGeneral == "miniamb2__caocao" then
          player.deputyGeneral = "miniamb__caocao"
          room:broadcastProperty(player, "deputyGeneral")
        end
      else
        if player.general == "miniamb__caocao" then
          player.general = "miniamb2__caocao"
          room:broadcastProperty(player, "general")
        elseif player.deputyGeneral == "miniamb__caocao" then
          player.deputyGeneral = "miniamb2__caocao"
          room:broadcastProperty(player, "deputyGeneral")
        end
      end
      table.forEach(player:getCardIds("h"), function(id)
        player.room:setCardMark(Fk:getCardById(id), "@@ercai-inhand", 1)
      end)
    end
  end,
})

ercai:addAcquireEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, ercai.name)
end)

ercai:addLoseEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, ercai.name, true)
end)

return ercai
