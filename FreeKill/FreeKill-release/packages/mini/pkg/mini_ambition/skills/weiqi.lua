local weiqi = fk.CreateSkill {
  name = "weiqi",
  tags = { Skill.Ambition },
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

Fk:loadTranslationTable{
  ["weiqi"] = "违器",
  [":weiqi"] = "<a href='AmbitionSkill'>移志技</a>，游戏开始时，你选择一名其他角色。"..
  "“违器”角色出牌阶段开始时，你可以观看其手牌并选择至多X张牌（X为你当前体力值），本回合其使用这些牌结算结束后，"..
  "昔：须交给你一张手牌；今：你可以使用一张同名牌。"..
  "其出牌阶段结束时，若其手牌中不包含此阶段你以此法选择的牌，或其死亡后，你变更“违器”目标并移志，然后摸两张牌。",

  ["#weiqi-choose"] = "违器：选择一名其他角色，其出牌阶段开始时，你选择其手牌并执行效果",
  [miniUtil.getAmbitionMarkFullName(weiqi.name)] = "违器",
  ["@[chara]weiqi"] = "违器",
  ["#weiqi-invoke"] = "违器：是否观看 %dest 的手牌并执行效果？",
  ["#weiqi-cards"] = "违器：选择至多%arg张牌，其使用这些牌后执行效果",
  ["#weiqi-give"] = "违器：请交给 %src 一张手牌",
  ["#weiqi-use"] = "违器：你可以使用一张【%arg】",

  ["$weiqi1"] = "吾本为曹氏宗女，今更为万民之母。",
  ["$weiqi2"] = "陛下慧而有德，臣妾亦当亲力为国。",
}

weiqi:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weiqi.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#weiqi-choose",
      skill_name = weiqi.name,
      cancelable = false,
    })[1]
    room:setPlayerMark(player, "@[chara]weiqi", to.id)
  end,
})

weiqi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weiqi.name) and target.phase == Player.Play and
      player:getMark("@[chara]weiqi") == target.id and not target:isKongcheng() and player.hp > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = weiqi.name,
      prompt = "#weiqi-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToChooseCards(player, {
      target = target,
      min = 1,
      max = player.hp,
      flag = { card_data = {{ target.general, target:getCardIds("h") }} },
      skill_name = weiqi.name,
      prompt = "#weiqi-cards:::"..math.min(player.hp, target:getHandcardNum()),
    })
    for _, id in ipairs(cards) do
      room:addTableMark(Fk:getCardById(id), "weiqi-inhand-turn", player.id)
    end
  end,
})

weiqi:addEffect(fk.EventPhaseEnd, {
  anim_type = "switch",
  can_trigger = function (self, event, target, player, data)
    return player:getMark("@[chara]weiqi") == target.id and target.phase == Player.Play and
      player:usedEffectTimes("#weiqi_2_trig", Player.HistoryPhase) > 0 and
      not table.find(target:getCardIds("h"), function (id)
        return table.contains(Fk:getCardById(id):getTableMark("weiqi-inhand-turn"), player.id)
      end) and
      miniUtil.canChangeAmbition(player, weiqi.name) and
      #player.room:getOtherPlayers(player, false) > 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    table.removeOne(targets, target)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#weiqi-choose",
      skill_name = weiqi.name,
      cancelable = false,
    })[1]
    room:setPlayerMark(player, "@[chara]weiqi", to.id)
    miniUtil.changeAmbition(player, weiqi.name)
    player:drawCards(2, weiqi.name)
  end,
})

weiqi:addEffect(fk.Deathed, {
  anim_type = "switch",
  can_trigger = function (self, event, target, player, data)
    return player:getMark("@[chara]weiqi") == target.id and
      miniUtil.canChangeAmbition(player, weiqi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    table.removeOne(targets, target)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#weiqi-choose",
        skill_name = weiqi.name,
        cancelable = false,
      })[1]
      room:setPlayerMark(player, "@[chara]weiqi", to.id)
    else
      room:setPlayerMark(player, "@[chara]weiqi", 0)
    end
    miniUtil.changeAmbition(player, weiqi.name)
    player:drawCards(2, weiqi.name)
  end,
})

weiqi:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("weiqi-inhand-turn") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.weiqi = data.card:getMark("weiqi-inhand-turn")
  end,
})

weiqi:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if not player.dead and data.extra_data and data.extra_data.weiqi and
      player:getMark("@[chara]weiqi") == target.id and table.contains(data.extra_data.weiqi, player.id) then
      if miniUtil.getAmbitionSkillState(player, weiqi.name) == miniUtil.AmbitionPast then
        return not target.dead
      else
        return player:canUse(Fk:cloneCard(data.card.name), { bypass_times = true })
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    if miniUtil.getAmbitionSkillState(player, weiqi.name) == miniUtil.AmbitionPast then
      event:setCostData(self, { tos = { target } })
    else
      event:setCostData(self, nil)
    end
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if miniUtil.getAmbitionSkillState(player, weiqi.name) == miniUtil.AmbitionPast then
      if not target:isKongcheng() then
        local card = room:askToCards(target, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = weiqi.name,
          prompt = "#weiqi-give:"..player.id,
          cancelable = false,
        })
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, weiqi.name, nil, false, target)
      end
    else
      local use = room:askToUseCard(player, {
        skill_name = weiqi.name,
        pattern = data.card.trueName,
        prompt = "#weiqi-use:::"..data.card.trueName,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if use then
        room:useCard(use)
      end
    end
  end,
})

weiqi:addAcquireEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, weiqi.name)
end)

weiqi:addLoseEffect(function(self, player)
  miniUtil.handleAmbitionSkillAcquireOrLose(player, weiqi.name, true)
end)

return weiqi
