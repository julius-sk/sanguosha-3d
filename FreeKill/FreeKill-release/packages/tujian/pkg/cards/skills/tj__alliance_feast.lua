-- 联军盛宴：你选择一个其他势力，对你和该势力的所有角色使用。你选择一项：1.回复 X 点体力；2.摸 X 张牌
-- （X 为该势力存活角色数）。然后该势力的每名目标角色各摸一张牌且重置其武将牌。
-- 选目标时点该势力的任意一名角色即可。
local skill = fk.CreateSkill {
  name = "tj__alliance_feast_skill",
}

Fk:loadTranslationTable{
  ["tj_alliance_feast_recover"] = "回复%arg点体力",
  ["tj_alliance_feast_draw"] = "摸%arg张牌",
}

skill:addEffect("cardskill", {
  prompt = "#tj__alliance_feast_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select == player or to_select.kingdom ~= player.kingdom
  end,
  target_filter = function(self, player, to_select, selected, _, card, extra_data)
    return #selected == 0 and to_select ~= player and
      Util.CardTargetFilter(self, player, to_select, selected, _, card, extra_data)
  end,
  on_use = function(self, room, use)
    local player = use.from
    local first = use.tos[1]
    if not first then return end
    local kingdom = first.kingdom
    for _, p in ipairs(room:getAlivePlayers()) do
      if p ~= first and p ~= player and p.kingdom == kingdom and not table.contains(use.tos, p) and
        not player:isProhibited(p, use.card) then
        use:addTarget(p)
      end
    end
    if not table.contains(use.tos, player) and not player:isProhibited(player, use.card) then
      use:addTarget(player)
    end
    use.extra_data = use.extra_data or {}
    use.extra_data.tj_feast_kingdom = kingdom
  end,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if to.dead then return end
    local kingdom = (effect.extra_data or {}).tj_feast_kingdom
    if to == from then
      local x = #table.filter(room.alive_players, function(p) return p.kingdom == kingdom end)
      if x == 0 then return end
      local choices = { "tj_alliance_feast_draw:::" .. x }
      if to:isWounded() then
        table.insert(choices, 1, "tj_alliance_feast_recover:::" .. x)
      end
      local choice = room:askToChoice(to, { choices = choices, skill_name = skill.name })
      if choice:startsWith("tj_alliance_feast_recover") then
        room:recover{ who = to, num = math.min(x, to.maxHp - to.hp), recoverBy = from, skillName = skill.name, card = effect.card }
      else
        to:drawCards(x, skill.name)
      end
    else
      to:drawCards(1, skill.name)
      if not to.dead then to:reset() end
    end
  end,
})

return skill
