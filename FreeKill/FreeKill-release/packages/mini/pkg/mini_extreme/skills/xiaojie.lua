local xiaojie = fk.CreateSkill {
  name = "mini__xiaojie",
  tags = { Skill.Force },
}

Fk:loadTranslationTable{
  ["mini__xiaojie"] = "枭捷",
  [":mini__xiaojie"] = "<a href='ForceSkill'>奋武技</a>，出牌阶段，你可以选择一名角色，若为你，弃置你区域内的一张牌；否则弃置其场上的一张牌，"..
  "视为使用一张【杀】或【酒】，然后此牌目标角色本回合受到的伤害+1。"..
  "若以此法被弃置牌的角色为你，此牌无次数限制；若以此法弃置的牌不是装备牌，此技能失效直到回合结束。",

  ["#mini__xiaojie"] = "枭捷：选择一名角色，弃置其场上的一张牌，然后视为使用一张【杀】或【酒】",
  ["#mini__xiaojie-use"] = "枭捷：视为使用一张【杀】或【酒】",
  ["@mini__xiaojie-turn"] = "枭捷 受到伤害+",

  ["$mini__xiaojie1"] = "平生不善女红，独爱刀枪斧钺！",
  ["$mini__xiaojie2"] = "愿效古之妇好，堪为巾帼英雄。"
}

local miniUtil = require "packages.mini.mini_util"
miniUtil.addForceSkillEffect(xiaojie)

xiaojie:addEffect("active", {
  anim_type = "offensive",
  times = function(self, player)
    return 1 + player:getMark("mini__xiaojie_force_times-round") - player:usedSkillTimes(xiaojie.name, Player.HistoryRound)
  end,
  prompt = function (self, player)
    return "#mini__xiaojie:::" .. (player:usedSkillTimes(xiaojie.name, Player.HistoryPhase) + 1)
  end,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xiaojie.name, Player.HistoryRound) < (1 + player:getMark("mini__xiaojie_force_times-round"))
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    if #selected == 0 then
      if to_select == player then
        return table.find(player:getCardIds("hej"), function (id)
          return not player:prohibitDiscard(id)
        end)
      else
        return #to_select:getCardIds("ej") > 0
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card_data = {}
    if target == player then
      local cards = table.filter(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end)
      if #cards > 0 then
        table.insert(card_data, { "$Hand", cards })
      end
    end
    if #target:getCardIds("e") > 0 then
      table.insert(card_data, { "$Equip", target:getCardIds("e") })
    end
    if #target:getCardIds("j") > 0 then
      table.insert(card_data, { "$Judge", target:getCardIds("j") })
    end
    local id = room:askToChooseCard(player, {
      target = target,
      flag = { card_data = card_data },
      skill_name = xiaojie.name,
    })
    local yes2 = Fk:getCardById(id).type ~= Card.TypeEquip
    room:throwCard(id, xiaojie.name, target, player)
    if player.dead then return end
    local names = player:getViewAsCardNames(xiaojie.name, { "slash", "analeptic" }, {}, nil, { bypass_times = target == player })
    if #names > 0 then
      local use = room:askToUseVirtualCard(player, {
        name = names,
        skill_name = xiaojie.name,
        prompt = "#mini__xiaojie-use",
        cancelable = false,
        extra_data = {
          bypass_times = target == player,
        },
        skip = true,
      })
      if use then
        room:useCard(use)
        for _, p in ipairs(use.tos) do
          if not p.dead then
            room:addPlayerMark(p, "@mini__xiaojie-turn", 1)
          end
        end
      end
    end
    if yes2 then
      room:invalidateSkill(player, xiaojie.name, "-turn")
    end
  end,
})

xiaojie:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@mini__xiaojie-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@mini__xiaojie-turn"))
  end,
})

return xiaojie
