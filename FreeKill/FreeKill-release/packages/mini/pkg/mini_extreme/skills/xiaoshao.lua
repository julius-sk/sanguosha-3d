local xiaoshao = fk.CreateSkill {
  name = "mini__xiaoshao",
  tags = { Skill.Rhyme },
}

Fk:loadTranslationTable{
  ["mini__xiaoshao"] = "萧韶",
  [":mini__xiaoshao"] = "<a href='RhymeSkill'>韵律技</a>，出牌阶段限一次，你可以："..
  "平，弃置一名角色一张牌，然后你令其视为使用一张无距离次数限制且不计入次数的【杀】，此【杀】指定你为目标时，你可以为此【杀】额外选择一个目标；"..
  "仄，令一名角色摸一张牌，然后其本回合使用的下一张牌无效。"..
  "转韵：出牌阶段，有角色使用【酒】结算结束后。",

  ["#mini__xiaoshao-level"] = "萧韶：弃置一名角色一张牌，令其视为使用一张无距离次数限制的【杀】",
  ["#mini__xiaoshao-oblique"] = "萧韶：令一名角色摸一张牌，其本回合使用的下一张牌无效",
  ["@@mini__xiaoshao-turn"] = "萧韶",
  ["#mini__xiaoshao-slash"] = "萧韶：请视为使用一张无距离次数限制的【杀】",
  ["#mini__xiaoshao-choose"] = "萧韶：你可以为此%arg额外指定一个目标",

  ["$mini__xiaoshao1"] = "箫韶九成，有凤来仪。",
  ["$mini__xiaoshao2"] = "箫弄凤鸣，凄凄断肠。",
}

local miniUtil = require "packages.mini.mini_util"

xiaoshao:addEffect("active", {
  anim_type = "support",
  card_num = 0,
  target_num = 1,
  prompt = function(self, player)
    if player:getSwitchSkillState(xiaoshao.name, false) == fk.SwitchYang then
      return "#mini__xiaoshao-level"
    else
      return "#mini__xiaoshao-oblique"
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(xiaoshao.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    if #selected == 0 then
      if player:getSwitchSkillState(xiaoshao.name, false) == fk.SwitchYang then
        return table.find(player:getCardIds("he"), function (id)
          return not player:prohibitDiscard(id)
        end)
      else
        return true
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if player:getSwitchSkillState(xiaoshao.name, false) == fk.SwitchYang then
      if target == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = xiaoshao.name,
          cancelable = false,
        })
      else
        local id = room:askToChooseCard(player, {
          target = target,
          flag = "he",
          skill_name = xiaoshao.name,
        })
        room:throwCard(id, xiaoshao.name, target, player)
      end
      if not target.dead then
        local use = room:askToUseVirtualCard(target, {
          name = "slash",
          skill_name = xiaoshao.name,
          prompt = "#mini__xiaoshao-slash",
          cancelable = false,
          extra_data = {
            bypass_distances = true,
            bypass_times = true,
            extraUse = true,
          },
          skip = true,
        })
        if use then
          use.extra_data = use.extra_data or {}
          use.extra_data.mini__xiaoshao = player
          room:useCard(use)
        end
      end
    else
      target:drawCards(1, xiaoshao.name)
      if not target.dead then
        room:setPlayerMark(target, "@@mini__xiaoshao-turn", 1)
      end
    end
  end,
})

xiaoshao:addEffect(fk.TargetConfirming, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, xiaoshao.name) and
      (data.extra_data or {}).mini__xiaoshao == player and
      #data:getExtraTargets({ bypass_distances = true, bypass_times = true }) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = data:getExtraTargets({ bypass_distances = true, bypass_times = true }),
      skill_name = xiaoshao.name,
      prompt = "#mini__xiaoshao-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { extra_data = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).extra_data[1])
  end,
})

xiaoshao:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@mini__xiaoshao-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(target, "@@mini__xiaoshao-turn", 0)
    data:setNullified()
  end,
})

xiaoshao:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(xiaoshao.name, true) and player.phase == Player.Play and data.card.name == "analeptic"
  end,
  on_refresh = function(self, event, target, player, data)
    miniUtil.changeRhyme(player, xiaoshao.name)
  end,
})

return xiaoshao
