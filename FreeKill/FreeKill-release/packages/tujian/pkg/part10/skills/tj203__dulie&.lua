-- General: 谋太史慈 (tj203__moutaishici) / 笃烈的附属技能：将“烈”当【杀】使用 (tj203__dulie&)
-- original（写法参考 ol/pkg/ol_ex/skills/jixi.lua, GPL-3.0）。说明见 tj203__dulie.lua。
local dulie_vs = fk.CreateSkill {
  name = "tj203__dulie&",
}

Fk:loadTranslationTable{
  ["tj203__dulie&"] = "笃烈",
  [":tj203__dulie&"] = "你可以将“烈”当无次数限制的不同副类别的【杀】使用。",
}

local MAIN = "tj203__dulie"
local PILE = "$tj203__lie"
local USED = "tj203__dulie_names" -- 这一批「烈」已经转化过的【杀】牌名

--- 这一批「烈」还能转化成哪些【杀】
---@param player Player
local function slashNames(player)
  local used = player:getTableMark(USED)
  return table.filter(Fk:getAllCardNames("b"), function(name)
    return Fk:cloneCard(name).trueName == "slash" and not table.contains(used, name)
  end)
end

dulie_vs:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj203__dulie-slash",
  expand_pile = PILE,
  interaction = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function(name)
      return Fk:cloneCard(name).trueName == "slash"
    end)
    local names = player:getViewAsCardNames(MAIN, slashNames(player))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getPile(PILE), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = MAIN
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function(self, player, use)
    use.extraUse = true
    player.room:addTableMarkIfNeed(player, USED, use.card.name)
  end,
  enabled_at_play = function(self, player)
    return #player:getPile(PILE) > 0 and #slashNames(player) > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getPile(PILE) > 0 and #slashNames(player) > 0
  end,
})

dulie_vs:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "slash" and table.contains(card.skillNames, MAIN)
  end,
})

-- AI（出牌阶段）：逐个试可用的【杀】牌名，用一张“烈”当它，挑推演收益最高的目标；响应时交给引擎默认方案。
dulie_vs:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return nil end
    local best, best_val = nil, 0
    for _, name in ipairs(spec.choices or {}) do
      ai.handler:update("Interaction", "1", "update", name)
      local cards = ai:getEnabledCards()
      local id = cards[1]
      if id then
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = targets, card = card }
              end)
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

return dulie_vs
