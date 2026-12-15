-- 谋周瑜 (tj191__mouzhouyu) / 融火 (tj191__ronghuo)
-- adapted from tenyear/pkg/tenyear_mou/skills/ronghuo.lua (FreeKill community package, GPL-3.0)

local tj191__ronghuo = fk.CreateSkill {
  name = "tj191__ronghuo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj191__ronghuo"] = "融火",
  [":tj191__ronghuo"] = "锁定技，你使用火【杀】或【火攻】造成的伤害改为X（X为全场势力数）。",
}

local function kingdomNum(room)
  local kingdoms = {}
  for _, p in ipairs(room.alive_players) do
    table.insertIfNeed(kingdoms, p.kingdom)
  end
  return #kingdoms
end

tj191__ronghuo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj191__ronghuo.name) and data.card and
      table.contains({"fire_attack", "fire__slash"}, data.card.name) and
      player.room.logic:damageByCardEffect() and
      data.damage ~= kingdomNum(player.room)
  end,
  on_use = function(self, event, target, player, data)
    -- the damage becomes X (number of kingdoms among living characters)
    data:changeDamage(kingdomNum(player.room) - data.damage)
  end,
})

return tj191__ronghuo
