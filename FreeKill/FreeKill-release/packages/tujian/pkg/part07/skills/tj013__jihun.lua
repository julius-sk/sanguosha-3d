-- General: 界典韦 (tj013__jiedianwei) / Skill: 戟魂
-- original
local jihun = fk.CreateSkill {
  name = "tj013__jihun",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj013__jihun"] = "戟魂",
  [":tj013__jihun"] = "锁定技，你用武器牌与其他角色拼点结算后：1.你对其造成1点雷电伤害。2.你本局游戏视为拥有该武器特效。3.你令其手牌上限减1直到其回合结束。",
  ["@$tj013__jihun"] = "戟魂",
  ["@tj013__jihun_maxcards"] = "戟魂 上限-",
}

---@return { [1]: ServerPlayer, [2]: Card }[]
local function jihunPairs(player, data)
  local ret = {}
  if data.from == player then
    if data.fromCard and data.fromCard.sub_type == Card.SubtypeWeapon then
      for _, to in ipairs(data.tos) do
        if data.results[to] and data.results[to].toCard then
          table.insert(ret, { to, data.fromCard })
        end
      end
    end
  elseif table.contains(data.tos, player) then
    local res = data.results[player]
    if res and res.toCard and res.toCard.sub_type == Card.SubtypeWeapon and data.fromCard then
      table.insert(ret, { data.from, res.toCard })
    end
  end
  return ret
end

jihun:addEffect(fk.PindianFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jihun.name) and #jihunPairs(player, data) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, pair in ipairs(jihunPairs(player, data)) do
      local to, weapon = pair[1], pair[2]
      -- 2. keep the weapon's effect for the rest of the game
      room:addTableMarkIfNeed(player, "@$tj013__jihun", weapon.name)
      if not to.dead then
        -- 3. hand limit -1 until the end of that player's turn
        room:addPlayerMark(to, "@tj013__jihun_maxcards", 1)
        -- 1. thunder damage
        room:damage{
          from = player,
          to = to,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = jihun.name,
        }
      end
      if player.dead then return end
    end
  end,
})

jihun:addEffect("filter", {
  skill_filter = function(self, player)
    local names = player:getTableMark("@$tj013__jihun")
    -- no hasSkill check here: hasSkill itself consults skill_filter (would recurse)
    if #names > 0 then
      local skills = {}
      for _, name in ipairs(names) do
        local card = Fk.all_card_types[name]
        if card and card.type == Card.TypeEquip then
          for _, s in ipairs(card:getEquipSkills(player)) do
            table.insertIfNeed(skills, s.name)
          end
        end
      end
      if #skills > 0 then return skills end
    end
  end,
})

jihun:addEffect("maxcards", {
  correct_func = function(self, player)
    return -player:getMark("@tj013__jihun_maxcards")
  end,
})

jihun:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@tj013__jihun_maxcards") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj013__jihun_maxcards", 0)
  end,
})

return jihun
