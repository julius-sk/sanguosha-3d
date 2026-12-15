-- General: 谋祝融 (tj113__mouzhurong) / Skill: 蛮后
-- 原创实现。判断：
--   * 平、仄共用「出牌阶段限一次」；转韵后此技能视为未发动过（同巧绽的做法）；
--   * 平：X 为此牌与你上一张使用的牌的点数差的绝对值；没有上一张牌时不能发动；
--   * 仄：「本回合未使用过」指你本回合未使用过的牌名；非伤害牌包括基本、普通锦囊、延时锦囊；
--   * 转韵：任何角色使用【南蛮入侵】时，你摸一张牌并转韵。
local manhou = fk.CreateSkill {
  name = "tj113__manhou",
  tags = { Skill.Rhyme },
}

Fk:loadTranslationTable{
  ["tj113__manhou"] = "蛮后",
  [":tj113__manhou"] = "韵律技，出牌阶段限一次，平：当你使用牌后，你可以对一名体力值或手牌数为X的角色造成1点伤害（X为此牌点数与你使用的上一张牌的点数之差）。仄：你可以将一张牌当本回合未使用过的非伤害牌使用。转韵：【南蛮入侵】被使用时，你摸一张牌。",
  [":tj113__manhou_yang"] = "韵律技，出牌阶段限一次，<font color=\"#E0DB2F\">平：当你使用牌后，你可以对一名体力值或手牌数为X的角色造成1点伤害（X为此牌点数与你使用的上一张牌的点数之差）。</font>仄：你可以将一张牌当本回合未使用过的非伤害牌使用。转韵：【南蛮入侵】被使用时，你摸一张牌。",
  [":tj113__manhou_yin"] = "韵律技，出牌阶段限一次，平：当你使用牌后，你可以对一名体力值或手牌数为X的角色造成1点伤害（X为此牌点数与你使用的上一张牌的点数之差）。<font color=\"#E0DB2F\">仄：你可以将一张牌当本回合未使用过的非伤害牌使用。</font>转韵：【南蛮入侵】被使用时，你摸一张牌。",

  ["#tj113__manhou-dmg"] = "蛮后：你可以对一名体力值或手牌数为 %arg 的角色造成1点伤害",
  ["#tj113__manhou"] = "蛮后：将一张牌当本回合未使用过的非伤害牌使用",
}

local function yang(player)
  return player:getSwitchSkillState(manhou.name, false) == fk.SwitchYang
end

local function usedThisPhase(player)
  return player:usedSkillTimes(manhou.name, Player.HistoryPhase) > 0
end

-- 记录你使用的上一张牌的点数
manhou:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(manhou.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.tj113__prev = player:getMark("tj113__last")
    room:setPlayerMark(player, "tj113__last", math.max(data.card.number, 0) + 100) -- +100 区分「没有上一张」
    room:addTableMarkIfNeed(player, "tj113__used_names-turn", data.card.name)
  end,
})

-- 平
manhou:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(manhou.name) or player.phase ~= Player.Play then return false end
    if not yang(player) or usedThisPhase(player) then return false end
    local prev = data.extra_data and data.extra_data.tj113__prev or 0
    if prev == 0 then return false end
    local x = math.abs(math.max(data.card.number, 0) - (prev - 100))
    return table.find(player.room.alive_players, function(p) return p.hp == x or p:getHandcardNum() == x end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = math.abs(math.max(data.card.number, 0) - (data.extra_data.tj113__prev - 100))
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return p.hp == x or p:getHandcardNum() == x end),
      min_num = 1,
      max_num = 1,
      skill_name = manhou.name,
      prompt = "#tj113__manhou-dmg:::" .. x,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:damage{ from = player, to = to, damage = 1, skillName = manhou.name }
  end,
})

-- 仄
manhou:addEffect("viewas", {
  anim_type = "special",
  prompt = "#tj113__manhou",
  pattern = ".",
  interaction = function(self, player)
    local all = table.filter(Fk:getAllCardNames("btd"), function(n) return not Fk:cloneCard(n).is_damage_card end)
    local used = player:getTableMark("tj113__used_names-turn")
    local names = table.filter(all, function(n) return not table.contains(used, n) end)
    names = player:getViewAsCardNames(manhou.name, names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local c = Fk:cloneCard(self.interaction.data)
    c.skillName = manhou.name
    c:addSubcards(cards)
    return c
  end,
  enabled_at_play = function(self, player)
    return not yang(player) and not usedThisPhase(player)
  end,
  enabled_at_response = function(self, player, response)
    return not response and not yang(player) and not usedThisPhase(player) and player.phase == Player.Play
  end,
})

-- 转韵：【南蛮入侵】被使用时
manhou:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(manhou.name) and data.card.trueName == "savage_assault"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, manhou.name)
    room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. manhou.name, player:getSwitchSkillState(manhou.name, true))
    player:setSkillUseHistory(manhou.name, 0, Player.HistoryPhase)
  end,
})

-- AI 平：对收益最高的（敌方）角色造成伤害
manhou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 0, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
      end,
    }
  end,
})

-- AI 仄：出牌阶段把最便宜的一张牌当收益最高的非伤害牌用；响应时交给默认方案
manhou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local spec = Fk.skills[self.skill_name]:interaction(ai.player)
    local best, best_val = nil, 0
    for _, name in ipairs(spec and spec.choices or {}) do
      ai.handler:update("Interaction", "1", "update", name)
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      local id = cards[1]
      if id then
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          local cost = ai:getCardValue(id, "keep_value") / 10
          for targets in self:searchTargetSelections(ai) do
            local tos = #targets > 0 and targets or card:getDefaultTarget(ai.player)
            if #tos > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = tos, card = card }
              end) - cost
              if v > best_val then best, best_val = { { id }, targets, name }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(id, false)
      end
    end
    return best, best_val
  end,
})

return manhou
