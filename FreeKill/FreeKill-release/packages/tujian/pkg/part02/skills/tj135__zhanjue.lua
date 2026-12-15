-- General: 谋刘谌 (tj135__mouliuchen) / Skill: 战绝 (tj135__zhanjue)
-- adapted from tenyear/tenyear_ex/skills/zhanjue.lua (heavily rewritten)
local zhanjue = fk.CreateSkill {
  name = "tj135__zhanjue",
}

Fk:loadTranslationTable{
  ["tj135__zhanjue"] = "战绝",
  [":tj135__zhanjue"] = "出牌阶段，你可以将所有非基本牌手牌或基本牌手牌当【决斗】使用（至少一张），然后你和因此受伤的角色各摸一张牌。若你本阶段以此法摸过至少三张牌，本阶段此技能失效。当成为过此技能目标的角色成为【决斗】的目标时，你可与其各失去一点体力。",

  ["#tj135__zhanjue"] = "战绝：将所有基本牌手牌或所有非基本牌手牌当【决斗】使用，然后你和受伤的角色各摸一张牌",
  ["tj135__zhanjue_basic"] = "所有基本牌",
  ["tj135__zhanjue_nonbasic"] = "所有非基本牌",
  ["#tj135__zhanjue-losehp"] = "战绝：你可以与 %dest 各失去1点体力",
  ["@@tj135__zhanjue"] = "战绝",
}

---@param player Player
---@param choice string
---@return integer[]
local function getCards(player, choice)
  return table.filter(player:getCardIds("h"), function (id)
    local card = Fk:getCardById(id)
    if card:getMark("@@tj135__qinwang-inhand-turn") > 0 then return false end
    if choice == "tj135__zhanjue_basic" then
      return card.type == Card.TypeBasic
    else
      return card.type ~= Card.TypeBasic
    end
  end)
end

zhanjue:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj135__zhanjue",
  interaction = function(self, player)
    local all_choices = { "tj135__zhanjue_basic", "tj135__zhanjue_nonbasic" }
    local choices = table.filter(all_choices, function (c)
      return #getCards(player, c) > 0
    end)
    if #choices == 0 then return end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if self.interaction == nil or self.interaction.data == nil then return end
    local ids = getCards(player, self.interaction.data)
    if #ids == 0 then return end
    local card = Fk:cloneCard("duel")
    card.skillName = zhanjue.name
    card:addSubcards(ids)
    return card
  end,
  after_use = function(self, player, use)
    local room = player.room
    -- "成为过此技能目标的角色"
    for _, p in ipairs(use.tos or {}) do
      if not p.dead then
        room:addTableMarkIfNeed(player, "tj135__zhanjue_targets", p.id)
        room:setPlayerMark(p, "@@tj135__zhanjue", 1)
      end
    end
    local targets = { player }
    if use.damageDealt then
      for _, p in ipairs(room:getAlivePlayers()) do
        if use.damageDealt[p] then
          table.insertIfNeed(targets, p)
        end
      end
    end
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not p.dead then
        local ids = p:drawCards(1, zhanjue.name)
        if p == player then
          room:addPlayerMark(player, "tj135__zhanjue-phase", #ids)
        end
      end
    end
    if not player.dead and player:getMark("tj135__zhanjue-phase") > 2 then
      room:invalidateSkill(player, zhanjue.name, "-phase")
    end
  end,
  enabled_at_play = function(self, player)
    return player:getMark("tj135__zhanjue-phase") < 3 and
      (#getCards(player, "tj135__zhanjue_basic") > 0 or #getCards(player, "tj135__zhanjue_nonbasic") > 0)
  end,
  enabled_at_response = Util.FalseFunc,
})

zhanjue:addEffect(fk.TargetConfirming, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhanjue.name) and data.card.trueName == "duel" and not target.dead and
      table.contains(player:getTableMark("tj135__zhanjue_targets"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhanjue.name,
      prompt = "#tj135__zhanjue-losehp::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, zhanjue.name)
    if not target.dead and target ~= player then
      room:loseHp(target, 1, zhanjue.name)
    end
  end,
})

-- AI: pick the cheaper half of the hand (never one holding a peach); every card beyond the first must be paid for
zhanjue:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return end
    local best, best_val = nil, 0
    for _, choice in ipairs(spec.choices or {}) do
      local ids = getCards(ai.player, choice)
      if not table.find(ids, function(id) return Fk:getCardById(id).trueName == "peach" end) then
        ai.handler:update("Interaction", "1", "update", choice)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = targets, card = card }
                logic:drawCards(ai.player, 1, self.skill_name)
              end) - 40 * (#ids - 1)
              if v > best_val then best, best_val = { {}, targets, choice }, v end
            end
          end
          ai:unSelectAllTargets()
        end
      end
    end
    return best, best_val
  end,
})
-- AI: trade 1 hp each only when it kills an enemy or I can clearly afford it
zhanjue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not (to and ai:isEnemy(to)) or ai.player.hp < 2 then return false end
    return to.hp <= 1 or ai.player.hp - to.hp >= 2
  end,
})

return zhanjue
