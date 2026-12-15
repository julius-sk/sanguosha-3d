-- General: 谋曹植 (tj024__moucaozhi)
-- Skill: 成章 (tj024__chengzhang)
-- original

local chengzhang = fk.CreateSkill{
  name = "tj024__chengzhang",
}

Fk:loadTranslationTable{
  ["tj024__chengzhang"] = "成章",
  [":tj024__chengzhang"] = "每你累计使用7张牌时，你增加一点体力上限并回复一点体力并从“散文” “活墨”“笔伐”“兴作“获得一个未获得过的技能，然后摸三张牌。",

  ["@tj024__chengzhang"] = "成章",
  ["#tj024__chengzhang-skill"] = "成章：请选择获得一个技能",
}

-- candidates per slot; the first skill name existing in the engine is used (packages: tenyear / yj / sp)
local pool = {
  { "sanwen" },
  { "huomo", "ty_ex__huomo", "mobile__huomo" },
  { "bifa", "sxfy__bifa" },
  { "xingzuo" },
}

-- skills of the pool this player can still gain (user 2026-12-14: once all four are gained, 成章 stops)
local function availableChoices(player)
  local got = player:getTableMark("tj024__chengzhang_got")
  local choices = {}
  for i, names in ipairs(pool) do
    if not table.contains(got, i) then
      for _, name in ipairs(names) do
        if Fk.skills[name] then
          if not player:hasSkill(name, true) then
            table.insert(choices, name)
          end
          break
        end
      end
    end
  end
  return choices
end

chengzhang:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(chengzhang.name, true) and #availableChoices(player) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj024__chengzhang", 1)
    if player:getMark("@tj024__chengzhang") >= 7 then
      room:setPlayerMark(player, "@tj024__chengzhang", 0)
      data.extra_data = data.extra_data or {}
      data.extra_data.tj024__chengzhang = true
    end
  end,
})

chengzhang:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chengzhang.name) and
      data.extra_data and data.extra_data.tj024__chengzhang and #availableChoices(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = chengzhang.name,
      }
      if player.dead then return end
    end
    local choices = availableChoices(player)
    if #choices > 0 then
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = chengzhang.name,
        prompt = "#tj024__chengzhang-skill",
        detailed = true,
      })
      for i, names in ipairs(pool) do
        if table.contains(names, choice) then
          room:addTableMark(player, "tj024__chengzhang_got", i)
        end
      end
      room:handleAddLoseSkills(player, choice)
      if player.dead then return end
    end
    player:drawCards(3, chengzhang.name)
  end,
})

chengzhang:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@tj024__chengzhang", 0)
end)

return chengzhang
