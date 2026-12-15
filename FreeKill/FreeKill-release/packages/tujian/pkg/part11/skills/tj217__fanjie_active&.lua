-- 解烦卫「烦解」给其他角色的附加技能  -- original
local skill = fk.CreateSkill {
  name = "tj217__fanjie_active&",
}

Fk:loadTranslationTable{
  ["tj217__fanjie_active&"] = "烦解",
  [":tj217__fanjie_active&"] = "出牌阶段，你可以选择一个与你距离为1的同势力“解烦卫”，令其失去1点体力，然后：若你已受伤，你回复1点体力并获得一个阴阳鱼；或若你手牌数小于体力上限，你获得两个阴阳鱼。",
  ["#tj217__fanjie_active&"] = "烦解：令一个距离为1的同势力“解烦卫”失去1点体力，你回复体力或获得阴阳鱼",
  ["tj217__fanjie_recover"] = "回复1点体力并获得一个阴阳鱼",
  ["tj217__fanjie_fish"] = "获得两个阴阳鱼",
}

local function choices(player)
  local ret = {}
  if player:isWounded() then table.insert(ret, "tj217__fanjie_recover") end
  if player:getHandcardNum() < player.maxHp then table.insert(ret, "tj217__fanjie_fish") end
  return ret
end

skill:addEffect("active", {
  anim_type = "support",
  prompt = "#tj217__fanjie_active&",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    return UI.ComboBox { choices = choices(player), all_choices = { "tj217__fanjie_recover", "tj217__fanjie_fish" } }
  end,
  can_use = function(self, player)
    return #choices(player) > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj217__fanjie") and
      to_select.kingdom == player.kingdom and (player:distanceTo(to_select) == 1 or to_select:distanceTo(player) == 1)
  end,
  on_use = function(self, room, effect)
    local player, unit = effect.from, effect.tos[1]
    local choice = self.interaction.data
    room:loseHp(unit, 1, "tj217__fanjie")
    if player.dead then return end
    local n = 2
    if choice == "tj217__fanjie_recover" then
      n = 1
      if player:isWounded() then
        room:recover{ who = player, num = 1, recoverBy = player, skillName = "tj217__fanjie" }
      end
    end
    if player.dead then return end
    room:addPlayerMark(player, "@tj02__yinyangfish", n)
    room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
  end,
})

-- AI：推演「解烦卫失去 1 体力 + 自己回复 1 点 / 摸两张（两个阴阳鱼约等于两张牌）」的收益，取正者。
-- 友方解烦卫只剩 1 体力时不用（会死）；敌方的解烦卫照用（掉血对我方有利）。
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local best, best_val = nil, 0
    for _, unit in ipairs(ai:getEnabledTargets()) do
      if not (ai:isFriend(unit) and unit.hp < 2) then
        for _, choice in ipairs(choices(player)) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:loseHp(unit, 1, "tj217__fanjie")
            if choice == "tj217__fanjie_recover" then
              logic:recover { who = player, num = 1, recoverBy = player, skillName = "tj217__fanjie" }
              logic:drawCards(player, 1, "tj217__fanjie")
            else
              logic:drawCards(player, 2, "tj217__fanjie")
            end
          end)
          if v > best_val then best, best_val = { {}, { unit }, choice }, v end
        end
      end
    end
    return best, best_val
  end,
})

return skill
