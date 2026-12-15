-- General: 谋廖化 (tj127__mouliaohua) / Skill: 伏枥 (tj127__fuli)
-- original
local fuli = fk.CreateSkill {
  name = "tj127__fuli",
}

Fk:loadTranslationTable{
  ["tj127__fuli"] = "伏枥",
  [":tj127__fuli"] = "每回合限一次，你可以减一点体力上限或失去一点体力视为使用一张不计次数的基本牌，然后你可以重铸一张同名牌恢复“当先”中一个删除的选项且并此技能本回合视为未发动过。",

  ["#tj127__fuli"] = "伏枥：减1点体力上限或失去1点体力，视为使用一张不计次数的基本牌",
  ["#tj127__fuli-cost"] = "伏枥：请选择一项代价",
  ["tj127__fuli_maxhp"] = "减1点体力上限",
  ["tj127__fuli_hp"] = "失去1点体力",
  ["#tj127__fuli-recast"] = "伏枥：你可以重铸一张【%arg】，恢复“当先”一个已删除的选项且“伏枥”本回合视为未发动过",
  ["#tj127__fuli-restore"] = "伏枥：选择“当先”要恢复的选项",
}

fuli:addEffect("viewas", {
  anim_type = "special",
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj127__fuli",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(fuli.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = fuli.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    use.extraUse = true
    local choice = room:askToChoice(player, {
      choices = { "tj127__fuli_maxhp", "tj127__fuli_hp" },
      skill_name = fuli.name,
      prompt = "#tj127__fuli-cost",
    })
    if choice == "tj127__fuli_hp" then
      room:loseHp(player, 1, fuli.name)
    else
      room:changeMaxHp(player, -1)
    end
  end,
  after_use = function (self, player, use)
    local room = player.room
    if player.dead or player:isNude() then return end
    local name = use.card.trueName
    local ids = table.filter(player:getCardIds("he"), function (id)
      return Fk:getCardById(id).trueName == name
    end)
    if #ids == 0 then return end
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      skill_name = fuli.name,
      prompt = "#tj127__fuli-recast:::"..name,
      cancelable = true,
    })
    if #cards == 0 then return end
    room:recastCard(cards, player, fuli.name)
    if player.dead then return end
    local removed = player:getTableMark("tj127__dangxian_removed")
    if #removed > 0 then
      local choices = table.map(removed, function (i)
        return "tj127__dangxian"..i
      end)
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = fuli.name,
        prompt = "#tj127__fuli-restore",
      })
      local index = table.indexOf(choices, choice)
      -- fix 2026-12-14：回答不在选项里时不再默默恢复第一个选项
      if index > 0 then
        table.remove(removed, index)
        room:setPlayerMark(player, "tj127__dangxian_removed", #removed > 0 and removed or 0)
        if player:hasSkill("tj127__dangxian", true) then
          local left = {}
          for i = 1, 3 do
            if not table.contains(removed, i) then
              table.insert(left, tostring(i))
            end
          end
          room:setPlayerMark(player, "@tj127__dangxian", table.concat(left, ","))
        end
      end
    end
    player:setSkillUseHistory(fuli.name, 0, Player.HistoryTurn)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(fuli.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(fuli.name, Player.HistoryTurn) == 0
  end,
})

fuli:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, fuli.name)
  end,
})

-- AI: in the play phase only while wounded (then the cost is an empty max-hp point):
-- 【桃】 if 2+ hp are missing (pay max hp first, still heals 1), else an extra 【杀】 at an enemy.
-- Responses (闪/濒死桃) use the engine default. Always recast a same-name card to reset.
fuli:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local lost = player:getLostHp()
    if lost < 1 or player.maxHp <= 2 then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(player)
    local choices = spec and spec.choices or {}
    if lost >= 2 and table.contains(choices, "peach") then return { {}, {}, "peach" }, 150 end
    if not (table.contains(choices, "slash") and player.hp >= 2) then return nil end
    ai.handler:update("Interaction", "1", "update", "slash")
    local card = ai:getSelectedCard()
    local best, best_v = nil, 0
    if card then
      for targets in self:searchTargetSelections(ai) do
        if #targets > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = targets, card = card }
          end) - 60
          if v > best_v then best, best_v = { {}, targets, "slash" }, v end
        end
      end
      ai:unSelectAllTargets()
    end
    return best, best_v
  end,
})
fuli:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if not table.contains(choices, "tj127__fuli_maxhp") then return { choices[1] }, 1 end
    if (player:isWounded() and player.maxHp > 1) or player.hp < 2 then return { "tj127__fuli_maxhp" }, 1 end
    return { "tj127__fuli_hp" }, 1
  end,
})
fuli:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= fuli.name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return fuli
