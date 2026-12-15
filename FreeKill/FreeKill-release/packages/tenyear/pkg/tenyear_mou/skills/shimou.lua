local shimou = fk.CreateSkill {
  name = "shimou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["shimou"] = "势谋",
  [":shimou"] = "转换技，游戏开始时可自选阴阳状态。出牌阶段限一次，你可以选择一名：阳：手牌数全场最少的角色；阴：手牌数全场最多的角色，"..
  "其将手牌调整至体力上限（至多摸五张），然后你选择一张普通锦囊牌牌名和一个目标，视为其使用之。若因此摸牌，你可以为此牌额外指定一个目标；"..
  "若因此弃牌，你可以令此牌额外结算一次。",

  ["#shimou-yang"] = "势谋：令一名手牌数全场最少的角色将手牌调整至体力上限，然后视为使用你指定目标的锦囊牌",
  ["#shimou-yin"] = "势谋：令一名手牌数全场最多的角色将手牌调整至体力上限，然后视为使用你指定目标的锦囊牌",
  ["#shimou-use"] = "势谋：选择 %dest 视为使用的锦囊牌名",
  ["#shimou-target"] = "势谋：选择 %dest 视为使用【%arg】的目标，至多%arg2个",
  ["#shimou-target2"] = "势谋：选择 %dest 视为使用【%arg】的目标",

  ["$shimou1"] = "臣未寒在胸之血，君何吝雨露雷霆？",
  ["$shimou2"] = "龙困浅滩，尚需云雨为济，况天子乎？",
}

local U = require "packages.utility.utility"

shimou:addAuxActiveSkill("shimou_active", {
  card_num = 0,
  card_filter = Util.FalseFunc,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    return UI.CardNameBox { choices = self.shimou_names }
  end,
  target_filter = Util.FalseFunc,
  target_num = 0,
})

shimou:addEffect("active", {
  anim_type = "switch",
  card_num = 0,
  target_num = 1,
  prompt = function (self, player)
    return "#shimou-"..player:getSwitchSkillState(shimou.name, false, true)
  end,
  max_phase_use_time = 1,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      if player:getSwitchSkillState(shimou.name, false) == fk.SwitchYang then
        return table.every(Fk:currentRoom().alive_players, function (p)
          return p:getHandcardNum() >= to_select:getHandcardNum()
        end)
      else
        return table.every(Fk:currentRoom().alive_players, function (p)
          return p:getHandcardNum() <= to_select:getHandcardNum()
        end)
      end
    end
  end,
  on_use = function(self, room, effect)
    local skillName = shimou.name
    local player = effect.from
    local target = effect.tos[1]
    U.SetSwitchSkillState(player, skillName, player:getSwitchSkillState(skillName, false))
    local n = target:getHandcardNum() - target.maxHp
    if n < 0 then
      target:drawCards(math.min(5, -n), skillName)
    elseif n > 0 then
      room:askToDiscard(target, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = skillName,
        cancelable = false,
      })
    end
    if player.dead or target.dead then return end

    local use_extra_data = { bypass_distances = true, bypass_times = true }

    ---@param card Card
    ---@return ServerPlayer[]
    local function getAvailableTargets(card)
      local tos = {}
      if target:prohibitUse(card) then return tos end
      for _, p in ipairs(room.alive_players) do
        if not target:isProhibited(p, card) and card.skill:modTargetFilter(target, p, {}, card, use_extra_data) then
          table.insert(tos, p)
        end
      end
      return tos
    end

    local names = room:getBanner(skillName)
    if type(names) ~= "table" then
      names = table.filter(Fk:getAllCardNames("t"), function(name)
        return not Fk.all_card_types[name].is_passive
      end)
      room:setBanner(skillName, names)
    end
    names = table.filter(names, function(name)
      local card = Fk:cloneCard(name, nil, nil, skillName)
      return #getAvailableTargets(card) > 0
    end)
    if #names == 0 then return end
    local name = names[1]
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "shimou_active",
      prompt = "#shimou-use::"..target.id,
      cancelable = false,
      extra_data = {
        shimou_names = names
      }
    })
    if (success and dat) then
      name = dat.interaction
    end
    local card = Fk:cloneCard(name, nil, nil, skillName)
    local card_skill = card:getSkill(target)
    if card_skill:getMinTargetNum(target) > 1 then
      local use = room:askToUseVirtualCard(player, {
        name = card.name,
        skill_name = skillName,
        prompt = "#shimou-target2::" .. target.id .. ":" .. card.name,
        cancelable = false,
        extra_data = {
          fix_user = target.id,
          bypass_times = true,
          bypass_distances = true,
          extraUse = true
        },
        skip = true
      })
      if use == nil then return end
      local tos = table.simpleClone(use.tos)
      room:useCard(use)
      if n > 0 and not target.dead then
        --默认其他目标都是副目标吧，考虑不了那么多了
        if player:isProhibited(tos[1], card) then return end
        local _tos = {}
        for _, p in ipairs(tos) do
          if p.dead or not card.skill:modTargetFilter(target, p, _tos, card, use_extra_data) then
            return
          end
          table.insert(_tos, p)
        end
        room:useCard({
          from = target,
          tos = tos,
          card = card,
          extraUse = true,
        })
      end
    else
      local num = (n >= 0 and 1 or 2)
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = num,
        targets = getAvailableTargets(card),
        skill_name = skillName,
        prompt = "#shimou-target::" .. target.id .. ":" .. card.name .. ":" .. num,
        cancelable = false,
        no_indicate = true
      })
      if #tos > 0 then
        room:useCard {
          from = target,
          tos = table.simpleClone(tos),
          card = Fk:cloneCard(name, nil, nil, skillName),
          extraUse = true,
        }
        if n > 0 and not target.dead then
          tos = table.filter(tos, function(p)
            return not (p.dead or target:isProhibited(p, card)) and
              card.skill:modTargetFilter(target, p, {}, card, use_extra_data)
          end)
          if #tos > 0 then
            room:useCard({
              from = target,
              tos = tos,
              card = card,
              extraUse = true,
            })
          end
        end
      end
    end
  end,
})

shimou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shimou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::shimou:yang", "tymou_switch:::shimou:yin" },
      skill_name = shimou.name,
      prompt = "#tymou_switch-choice:::shimou",
    })
    choice = choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin
    U.SetSwitchSkillState(player, shimou.name, choice)
  end,
})

return shimou
