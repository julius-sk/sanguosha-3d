-- General: tj066__mouyujin (谋于禁)  Skill: tj066__suwu (肃伍)
-- original
local skill = fk.CreateSkill {
  name = "tj066__suwu",
}

Fk:loadTranslationTable{
  ["tj066__suwu"] = "肃伍",
  [":tj066__suwu"] = "每回合限一次，你可以将一名角色的一张“伍”牌当任意基本牌使用或打出。",

  ["#tj066__suwu"] = "肃伍：你可以将一名角色的一张“伍”当任意基本牌使用或打出",
}

local pile = "tj066__wu"

---@param room AbstractRoom
---@return integer[]
local function getWuCards(room)
  local ids = {}
  for _, p in ipairs(room.alive_players) do
    table.insertTable(ids, p:getPile(pile))
  end
  return ids
end

skill:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj066__suwu",
  expand_pile = function(self, player)
    return getWuCards(Fk:currentRoom())
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(skill.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(getWuCards(Fk:currentRoom()), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = skill.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(skill.name, Player.HistoryTurn) == 0 and #getWuCards(Fk:currentRoom()) > 0
  end,
  enabled_at_response = function(self, player, response)
    return player:usedSkillTimes(skill.name, Player.HistoryTurn) == 0 and #getWuCards(Fk:currentRoom()) > 0
  end,
})

-- AI（出牌阶段）：用一张“伍”当【桃】（受伤时）或【杀】，优先拿非队友的“伍”，自己最后一张“伍”不用（留着免疫黑色伤害牌）。
-- 动用队友的“伍”会拿掉其增益，收益扣 30。响应（闪/桃/杀）交给引擎默认方案。
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local spec = Fk.skills[self.skill_name]:interaction(player)
    if not spec then return nil end
    local best, best_val = nil, 0
    for _, name in ipairs({ "peach", "slash" }) do
      if table.contains(spec.choices or {}, name) and (name ~= "peach" or player:isWounded()) then
        for _, p in ipairs(ai.room.alive_players) do
          local wu = p:getPile(pile)
          if #wu > 0 and (p ~= player or #wu > 1) then
            local id = wu[1]
            ai.handler:update("Interaction", "1", "update", name)
            ai:selectCard(id, true)
            local card = ai:getSelectedCard()
            if card then
              local penalty = (ai:isFriend(p) and p ~= player) and 30 or 0
              for targets in self:searchTargetSelections(ai) do
                local tos = #targets > 0 and targets or (name == "peach" and { player } or nil)
                if tos then
                  local v = ai:getBenefitOfEvents(function(logic)
                    logic:useCard { from = player, tos = tos, card = card }
                  end) - penalty
                  if v > best_val then best, best_val = { { id }, targets, name }, v end
                end
              end
            end
            ai:unSelectAllTargets()
            ai:selectCard(id, false)
          end
        end
      end
    end
    return best, best_val
  end,
})

return skill
