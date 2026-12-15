
local yishuang = fk.CreateSkill{
  name = "mini__yishuang",
}

Fk:loadTranslationTable{
  ["mini__yishuang"] = "宜霜",
  [":mini__yishuang"] = "结束阶段，你可以令任意名体力值颜色与你相同的角色失去1点体力。",

  ["#mini__yishuang-choose"] = "宜霜：你可以令任意名体力值颜色与你相同的角色失去1点体力",

  ["$mini__yishuang1"] = "万花低眉处，吾心不肯垂。",
  ["$mini__yishuang2"] = "霜浓色暖，谁言花无骨。",
}

---@param p ServerPlayer
---@return "green" | "yellow" | "red"
local function getHpColor(p)
  local r = p.hp * 3
  return r > 2 * p.maxHp and "green" or r > p.maxHp and "yellow" or "red"
end

yishuang:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yishuang.name) and player.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player.room:getAlivePlayers(false), function(p)
      return getHpColor(p) == getHpColor(player)
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = yishuang.name,
      prompt = "#mini__yishuang-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        player.room:loseHp(p, 1, yishuang.name, player)
      end
    end
  end,
})

yishuang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = #ai:getEnabledTargets(),
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:loseHp(p, 1, yishuang.name, ai.player)
      end,
    })
  end,
})

return yishuang
