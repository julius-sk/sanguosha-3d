-- General: 谋关羽 (tj097__mouguanyu) / Skill: 倨傲
-- adapted from tenyear/pkg/tenyear_mou/skills/juao.lua
local juao = fk.CreateSkill {
  name = "tj097__juao",
}

Fk:loadTranslationTable{
  ["tj097__juao"] = "倨傲",
  [":tj097__juao"] = "出牌阶段限一次，你可弃置一张牌视为对攻击范围内任意名其他角色使用一张【杀】或普通锦囊牌，若如此做，此牌目标下次使用【杀】或普通锦囊牌必须指定你为目标，且无距离次数限制。",

  ["#tj097__juao"] = "倨傲：弃置一张牌，视为对攻击范围内任意名其他角色使用一张【杀】或普通锦囊牌",
  ["#tj097__juao-use"] = "倨傲：视为对攻击范围内任意名其他角色使用【%arg】",
  ["#tj097__juao-use2"] = "倨傲：视为对%dest使用【%arg】",
  ["@@tj097__juao"] = "倨傲",

}

juao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj097__juao",
  card_num = 1,
  target_num = 0,
  max_phase_use_time = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local all_names = Fk:getAllCardNames("t")
    table.insert(all_names, 1, "slash")
    local names = {}
    all_names = table.filter(all_names, function(name)
      local card = Fk:cloneCard(name, nil, nil, juao.name)
      if not card.is_passive then
        local tos = card:getFixedTargets(player)
        if tos == nil or #tos > 1 or (#tos == 1 and tos[1] ~= player) then
          --这里不必检测对目标的合法性
          if player:canUse(card, { bypass_times = true }) then
            table.insert(names, name)
          end
          return true
        end
      end
    end)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  on_use = function(self, room, effect)
    local skillName = juao.name
    local player = effect.from
    room:throwCard(effect.cards, skillName, player, player)
    if player.dead then return end
    local card = Fk:cloneCard(effect.interaction_data, nil, nil, skillName)
    local card_skill = card:getSkill(player)
    if card_skill:getMinTargetNum(player) > 1 then
      --实测先提前确定攻击范围内的角色，后续不进行二次检测
      local tos = table.filter(room:getAlivePlayers(), function(p)
        return player:inMyAttackRange(p)
      end)
      for _, p in ipairs(tos) do
        if player.dead then break end
        if p:isAlive() then
          local use = room:askToUseVirtualCard(player, {
            name = card.name,
            skill_name = skillName,
            prompt = "#tj097__juao-use2::" .. p.id .. ":" .. card.name,
            cancelable = true,
            extra_data = {
              bypass_distances = true,
              exclusive_targets = { p.id },
              extraUse = true
            },
            skip = true
          })
          if use then
            room:addTableMarkIfNeed(p, "@@tj097__juao", player)
            room:useCard(use)
          end
        end
      end
    else
      local tos = table.filter(card:getAvailableTargets(player, { bypass_times = true, bypass_distances = true }), function(p)
        return player:inMyAttackRange(p)
      end)
      -- 弃的可能正是武器（攻击范围变小），或该牌对范围内角色都不合法：没有目标就不能使用
      if #tos == 0 then return end
      tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = #tos,
        targets = tos,
        skill_name = skillName,
        prompt = "#tj097__juao-use:::" .. card.name,
        cancelable = false,
      })
      if #tos > 0 then
        for _, p in ipairs(tos) do
          room:addTableMarkIfNeed(p, "@@tj097__juao", player)
        end
        room:useCard {
          from = player,
          card = card,
          tos = tos,
          extraUse = true,
        }
      end
    end
  end,
})

juao:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    if from and to and card and (card.trueName == "slash" or card:isCommonTrick()) then
      if from:getMark("@@tj097__juao") ~= 0 then
        --FIXME: 实际上只需要第一个目标选关羽即可，目前实现不了
        return card:getFixedTargets(from) == nil and not table.contains(from:getTableMark("@@tj097__juao"), to)
      end
    end
  end,
})

juao:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return card and to and (card.trueName == "slash" or card:isCommonTrick()) and
      table.contains(player:getTableMark("@@tj097__juao"), to)
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and (card.trueName == "slash" or card:isCommonTrick()) and
      table.contains(player:getTableMark("@@tj097__juao"), to)
  end,
})

--线上实测这部分是由关羽来发动的，会被无效，十分离谱
juao:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj097__juao") ~= 0 and (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    if table.hasIntersection(player:getTableMark("@@tj097__juao"), data.tos) then
      data.extraUse = true
    end
    player.room:setPlayerMark(player, "@@tj097__juao", 0)
  end,
})

-- AI：只用【杀】这一种（对攻击范围内所有敌人各一刀，代价一张最不值钱的非武器牌）；
-- 收益按模拟对这些敌人使用【杀】计算，没有敌人在范围内就不用
juao:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = table.filter(player:getCardIds("he"), function(id)
      return not player:prohibitDiscard(id) and Fk:getCardById(id).sub_type ~= Card.SubtypeWeapon
    end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local card = Fk:cloneCard("slash", nil, nil, self.skill_name)
    local tos = table.filter(card:getAvailableTargets(player, { bypass_times = true, bypass_distances = true }), function(p)
      return player:inMyAttackRange(p) and ai:isEnemy(p)
    end)
    if #tos == 0 then return nil end
    local v = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ cards[1] }, self.skill_name, player, player)
      logic:useCard { from = player, tos = tos, card = card }
    end)
    if v <= 0 then return nil end
    return { { cards[1] }, {}, "slash" }, v
  end,
})
-- 选目标：攻击范围内的敌人全选；没有敌人（不可取消）就只选一个非队友，实在没有选第一个
juao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local ret = table.filter(targets, function(p) return ai:isEnemy(p) end)
    if #ret == 0 then
      ret = { table.find(targets, function(p) return not ai:isFriend(p) end) or targets[1] }
    end
    return ret, 1
  end,
})

return juao
