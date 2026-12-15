-- General: tj344__yanxiang (阎象)  Skill: tj344__suishi (邃识)
-- adapted from tenyear/tenyear_huicui/skills/suishiy.lua
local suishiy = fk.CreateSkill {
  name = "tj344__suishi",
}

Fk:loadTranslationTable{
  ["tj344__suishi"] = "邃识",
  [":tj344__suishi"] = "一名角色的结束阶段，若其手牌数不小于体力值，你可以声明一个伤害牌牌名，其可以将一张牌当之使用，受到此牌伤害的角色不能使用与造成伤害的牌颜色相同的牌直到其回合结束。",

  ["#tj344__suishi-invoke"] = "邃识：选择一种伤害牌，%dest 可以将一张牌当此牌使用",
  ["#tj344__suishi-use"] = "邃识：你可以将一张牌当【%arg】使用",
  ["@tj344__suishi"] = "邃识",

}

local U = require "packages.utility.utility"

suishiy:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return not target.dead and target.phase == Player.Finish and player:hasSkill(suishiy.name) and
      target:getHandcardNum() >= target.hp
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cardMap = room:getBanner(suishiy.name)
    local names = {}
    if cardMap == nil then
      cardMap = {}
      local temp = {}
      local name
      for _, card in ipairs(Fk.cards) do
        if not table.contains(room.disabled_packs, card.package.name) and not card.is_derived then
          if card.is_damage_card then
            name = card.trueName
            if card.type == Card.TypeBasic then
              table.insertIfNeed(names, name)
              cardMap[name] = cardMap[name] or {}
              table.insertIfNeed(cardMap[name], card.name)
            else
              table.insertIfNeed(temp, name)
              cardMap[name] = cardMap[name] or {}
              table.insertIfNeed(cardMap[name], card.name)
            end
          end
        end
      end
      names = table.connect(names, temp)
      cardMap["AllCardNames"] = names
      room:setBanner(suishiy.name, cardMap)
    else
      names = cardMap["AllCardNames"]
    end
    local choices = U.askForChooseCardNames(room, player, names, 1, 1, suishiy.name,
      "#tj344__suishi-invoke::"..target.id, nil, true)
    if #choices == 1 then
      event:setCostData(self, { tos = { target }, choice = choices[1], choices = cardMap[choices[1]] })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = target.room
    local choice = event:getCostData(self).choice
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice,
      toast = true,
    }
    room:askToUseVirtualCard(target, {
      name = event:getCostData(self).choices,
      skill_name = suishiy.name,
      prompt = "#tj344__suishi-use:::"..choice,
      cancelable = true,
      card_filter = {
        n = 1,
      },
    })
  end,
})

suishiy:addEffect(fk.CardUseFinished, {
  can_refresh = function (self, event, target, player, data)
    return not player.dead and data.card and table.contains(data.card.skillNames, suishiy.name) and
      data.card.color ~= Card.NoColor and data.damageDealt and data.damageDealt[player]
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@tj344__suishi", data.card:getColorString())
  end,
})

suishiy:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj344__suishi", 0)
  end,
})

suishiy:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    local colors = player:getTableMark("@tj344__suishi")
    if #colors > 0 then
      return not card:matchVSPattern(".|.|^(" .. table.concat(colors, ",") .. ")")
    end
  end,
})

-- AI：只给友方（含自己）声明；有敌人在其攻击范围内声明【杀】，否则优先【决斗】。敌方回合结束时不发动。
-- 声明牌名走 U.askForChooseCardNames（CustomDialog），由 newChooseCardNamesStrategy 处理（引擎补丁，见 ai-guide §2.9(e)）。
suishiy:addAI(Fk.Ltk.AI.newChooseCardNamesStrategy {
  choose_names = function(self, ai)
    local prop = ai.data.component.model.prop
    local pid = tonumber((prop.prompt or ""):match("::(%-?%d+)"))
    local to = pid and ai.room:getPlayerById(pid)
    if not (to and ai:isFriend(to)) or to:isNude() then return {}, 0 end
    local in_range = table.find(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and to:inMyAttackRange(p)
    end)
    local pref = in_range and { "slash", "duel" } or { "duel", "slash" }
    for _, n in ipairs(pref) do
      if table.contains(prop.choices, n) then return { n }, 1 end
    end
    return {}, 0
  end,
})

-- AI：被邃识的角色把一张牌当声明的牌使用（askToUseVirtualCard → virtual_viewas 面板），收益 > 0 才用。
suishiy:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then return nil end
    local player, extra = ai.player, ai.data[4] or {}
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      for _, name in ipairs(extra.choices or {}) do
        local card = Fk:cloneCard(name)
        card:addSubcard(id)
        card.skillName = self.skill_name
        local options = {}
        local n = card:getSkill(player):getMinTargetNum(player)
        if n == 0 then
          options = { {} }
        elseif n == 1 then
          for _, p in ipairs(card:getAvailableTargets(player, extra)) do table.insert(options, { p }) end
        end
        for _, tos in ipairs(options) do
          local sim = #tos > 0 and tos or card:getDefaultTarget(player, extra)
          if #sim > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = sim, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, tos, name }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return suishiy
