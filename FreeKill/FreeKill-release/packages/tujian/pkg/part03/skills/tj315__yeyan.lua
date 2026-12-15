-- General: tj315__simahui (司马徽)  Skill: 业炎
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianjie_yeyan.lua (FreeKill community package, GPL-3.0)

local yeyan = fk.CreateSkill {
  name = "tj315__yeyan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj315__yeyan"] = "业炎",
  [":tj315__yeyan"] = "限定技，出牌阶段，你可以选择至多三名角色，对这些角色造成共计至多3点火焰伤害（若你将对一名角色分配2点或更多火焰伤害，你须先弃置四张花色各不相同的手牌和龙凤印）。",
}

yeyan:addEffect("active", {
  anim_type = "offensive",
  min_target_num = 1,
  max_target_num = 3,
  min_card_num = 0,
  max_card_num = 4,
  prompt = function(self, player, selected_cards)
    local yeyan_type = self.interaction.data
    if yeyan_type == "great_yeyan" then
      return "#yeyan-great"
    elseif yeyan_type == "middle_yeyan" then
      if #selected_cards ~= 4 then
        return "#yeyan-middle"
      else
        return "#yeyan-middle-choose"
      end
    else
      return "#yeyan-small"
    end
  end,
  interaction = UI.ComboBox { choices = {"small_yeyan", "middle_yeyan", "great_yeyan"} },
  target_tip = function(self, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return end
    if #selected == 0 then
      return { {content = self.interaction.data, type = "normal"} }
    else
      if to_select == selected[1] then
        return { {content = self.interaction.data, type = "warning"} }
      elseif table.contains(selected, to_select) then
        return { {content = "small_yeyan", type = "warning"} }
      else
        return { {content = "small_yeyan", type = "normal"} }
      end
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yeyan.name, Player.HistoryGame) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return self.interaction.data ~= "small_yeyan" and #selected < 4 and
      table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select) and
      table.every(selected, function (id)
      return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
    end)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if self.interaction.data == "small_yeyan" then
      return #selected_cards == 0 and #selected < 3
    elseif self.interaction.data == "middle_yeyan" then
      return #selected_cards == 4 and #selected < 2
    else
      return #selected_cards == 4 and #selected == 0
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local first = effect.tos[1]
    local max_damage = 1
    if self.interaction.data == "middle_yeyan" then
      max_damage = 2
    elseif self.interaction.data == "great_yeyan" then
      max_damage = 3
    end
    room:sortByAction(effect.tos)
    if #effect.cards > 0 then
      room:throwCard(effect.cards, yeyan.name, player, player)
    end
    -- 牌面：分配2点或更多时，须先弃置四张花色各不相同的手牌和龙凤印（不失去体力）
    if max_damage > 1 then
      room:setPlayerMark(player, "@@tj315__dragon_mark", 0)
      room:setPlayerMark(player, "@@tj315__phoenix_mark", 0)
      room:handleAddLoseSkills(player, "-tj315__yeyan|-tj315__huoji|-tj315__lianhuan", nil, false)
    end
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = (p == first) and max_damage or 1,
          damageType = fk.FireDamage,
          skillName = yeyan.name,
        }
      end
    end
  end,
})

-- 限定技，只用小业炎（不弃牌、不丢印）：敌人 >= 2，或有敌人只剩 1 点体力时，各 1 点火伤给至多三名敌人
yeyan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local enemies = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
    table.sort(enemies, function(a, b) return a.hp + a.shield < b.hp + b.shield end)
    if #enemies == 0 then return nil end
    if #enemies < 2 and enemies[1].hp + enemies[1].shield > 1 then return nil end
    return { {}, table.slice(enemies, 1, 4), "small_yeyan" }, 150 * math.min(3, #enemies)
  end,
})

return yeyan
