-- General: 界于吉 (tj284__jieyuji) / Skill: 缠怨（由“蛊惑”给质疑失败的角色）
-- adapted from ol/pkg/ol_ex/skills/chanyuan.lua (GPL-3.0) 的失效部分；其余为原创。
-- 判断：
--   * 「普通技能」按 2026-12-12 的鉴古裁定：锁定技也算，主公技 / 限定技 / 觉醒技 / 使命技 / 附加技能不算；
--   * 「交给于吉」：交给令其获得缠怨的那名于吉（记在标记里）；于吉已死亡则不能发动。
local chanyuan = fk.CreateSkill {
  name = "tj284__chanyuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj284__chanyuan"] = "缠怨",
  [":tj284__chanyuan"] = "锁定技，你不能质疑“蛊惑”；若你的体力值不大于1，你的其他技能失效。你的每个回合开始时，你失去一点体力。出牌阶段，你可以将你的一个普通技能交给于吉然后失去缠怨。",

  ["#tj284__chanyuan"] = "缠怨：将你的一个普通技能交给 %src，然后失去“缠怨”",
}

local function normalSkills(player)
  return table.filter(player:getSkillNameList(), function(name)
    if name == chanyuan.name then return false end
    local s = Fk.skills[name]
    if not s or s:hasTag(Skill.Lord) or s:hasTag(Skill.Limited) or s:hasTag(Skill.Wake) or s:hasTag(Skill.Quest) then
      return false
    end
    if name:endsWith("&") or s:hasTag(Skill.AttachedKingdom) then return false end
    return true
  end)
end

-- 不能质疑：由蛊惑在挑选质疑者时排除

-- 体力值不大于1时，其他技能失效
chanyuan:addEffect("invalidity", {
  recheck_invalidity = true,
  invalidity_func = function(self, from, skill)
    return from:hasSkill(chanyuan.name, false, true) and from.hp <= 1 and skill.name ~= chanyuan.name and
      skill:isPlayerSkill(from)
  end,
})

chanyuan:addEffect(fk.TurnStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chanyuan.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, chanyuan.name)
  end,
})

chanyuan:addEffect("active", {
  anim_type = "support",
  prompt = function(self, player)
    return "#tj284__chanyuan:" .. player:getMark("tj284__chanyuan_src")
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local names = normalSkills(player)
    if #names == 0 then return end
    return UI.ComboBox { choices = names }
  end,
  can_use = function(self, player)
    local src = Fk:currentRoom():getPlayerById(player:getMark("tj284__chanyuan_src"))
    return src and not src.dead and src ~= player and #normalSkills(player) > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local name = self.interaction.data
    local src = room:getPlayerById(player:getMark("tj284__chanyuan_src"))
    if not name or not table.contains(normalSkills(player), name) or not src or src.dead then return end
    room:handleAddLoseSkills(player, "-" .. name)
    room:handleAddLoseSkills(src, name)
    room:handleAddLoseSkills(player, "-" .. chanyuan.name)
  end,
})

-- AI: hand a skill back to 于吉 (and drop 缠怨) when 于吉 is a friend, or when the hp loss is getting deadly
chanyuan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local src = ai.room:getPlayerById(player:getMark("tj284__chanyuan_src"))
    if not src then return nil end
    if not (ai:isFriend(src) or player.hp <= 2) then return nil end
    local names = normalSkills(player)
    if #names == 0 then return nil end
    -- give the last-listed skill (usually not the general's main skill)
    return { {}, {}, names[#names] }, 100
  end,
})

chanyuan:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "tj284__chanyuan_src", 0)
end)

return chanyuan
