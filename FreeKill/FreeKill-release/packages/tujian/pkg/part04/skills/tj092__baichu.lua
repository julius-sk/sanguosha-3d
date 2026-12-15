-- General: tj092__jieguojia (界郭嘉)  Skill: 百出
-- 原创技能（无官方对应）。消耗谋略值（标记 @tj092__moulve）视为使用锦囊。
-- 【知己知彼】【以逸代劳】用国战（hegemony 包）的 known_both / await_exhausted；其余为牌堆里的普通牌。
-- 没装对应牌包时该选项不出现。

local baichu = fk.CreateSkill {
  name = "tj092__baichu",
}

Fk:loadTranslationTable{
  ["tj092__baichu"] = "百出",
  [":tj092__baichu"] = "每回合每种锦囊限一次，你可以消耗1-3点谋略值，视为使用对应的牌：1，【知己知彼】或【以逸代劳】；"..
  "2，【借刀杀人】或【逐近弃远】；3，【无懈可击】或【洞烛先机】。",

  ["#tj092__baichu"] = "百出：消耗谋略值视为使用锦囊（1：知己知彼/以逸代劳；2：借刀杀人/逐近弃远；3：无懈可击/洞烛先机）",
}

local cost = {
  known_both = 1,
  await_exhausted = 1,
  collateral = 2,
  chasing_near = 2,
  nullification = 3,
  foresight = 3,
}
local all_names = { "known_both", "await_exhausted", "collateral", "chasing_near", "nullification", "foresight" }

--- 现在付得起、本回合还没用过的牌名
local function affordable(player)
  local used = player:getTableMark("tj092__baichu-turn")
  local n = player:getMark("@tj092__moulve")
  return table.filter(all_names, function(name)
    return Fk.all_card_types[name] ~= nil and cost[name] <= n and not table.contains(used, name)
  end)
end

baichu:addEffect("viewas", {
  anim_type = "control",
  pattern = table.concat(all_names, ","),
  prompt = "#tj092__baichu",
  interaction = function(self, player)
    local names = player:getViewAsCardNames(baichu.name, affordable(player))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data or not table.contains(affordable(player), self.interaction.data) then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = baichu.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:removePlayerMark(player, "@tj092__moulve", cost[use.card.name] or 0)
    room:addTableMark(player, "tj092__baichu-turn", use.card.name)
  end,
  enabled_at_play = function(self, player)
    return table.find(affordable(player), function(name) return name ~= "nullification" end) ~= nil
  end,
  enabled_at_response = function(self, player, response)
    return not response and table.contains(affordable(player), "nullification")
  end,
})

-- AI（出牌阶段）：按 洞烛先机 > 逐近弃远 > 以逸代劳 > 知己知彼 的顺序找第一个合理用法：
-- 增益牌（洞烛/以逸）目标里不能有敌人，损人的牌（逐近/知己）目标必须全是敌人；借刀杀人不主动用。
-- 无懈可击等响应交给引擎默认（只挡对己方不利的）
local baichu_good = { foresight = true, await_exhausted = true }
local baichu_order = { "foresight", "chasing_near", "await_exhausted", "known_both" }
baichu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    local choices = spec and spec.choices or {}
    for i, name in ipairs(baichu_order) do
      if table.contains(choices, name) then
        ai.handler:update("Interaction", "1", "update", name)
        local card = ai:getSelectedCard()
        if card then
          if ai:okButtonEnabled() and #ai:getEnabledTargets() == 0 then
            return { {}, {}, name }, 60 - i
          end
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 and table.every(targets, function(p)
              if baichu_good[name] then return not ai:isEnemy(p) end
              return ai:isEnemy(p)
            end) then
              ai:unSelectAllTargets()
              return { {}, targets, name }, 60 - i
            end
          end
          ai:unSelectAllTargets()
        end
      end
    end
    return nil
  end,
})

return baichu
