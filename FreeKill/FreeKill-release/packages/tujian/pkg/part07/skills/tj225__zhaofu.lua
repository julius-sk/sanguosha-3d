-- General: 谋孙休 (tj225__mousunxiu) / Skill: 诏缚 (tj225__zhaofu)
-- 图鉴原创（官方孙休「诏缚」是攻击范围类效果）；刺【杀】用用间篇的 stab__slash（gamemode/pkg/espionage_cards）
local zhaofu = fk.CreateSkill{
  name = "tj225__zhaofu",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj225__zhaofu"] = "诏缚",
  [":tj225__zhaofu"] = "主公技，锁定技，吴势力角色的杀视为刺【杀】且无视防具。吴势力角色的回合结束阶段，你可令其摸一张牌，若其手牌数大于体力值则将一张牌置于牌堆顶。",

  ["#tj225__zhaofu-invoke"] = "诏缚：你可以令 %dest 摸一张牌（若其手牌数大于体力值则须将一张牌置于牌堆顶）",
  ["#tj225__zhaofu-put"] = "诏缚：将一张牌置于牌堆顶",
}

local function hasLord(room)
  return table.find(room.alive_players, function(p) return p:hasSkill(zhaofu.name) end)
end

-- 吴势力角色的【杀】视为刺【杀】（普通【杀】才转，火杀雷杀等属性杀保持原样会丢失属性，所以只转无属性的）
zhaofu:addEffect("filter", {
  card_filter = function(self, card, player)
    return card.name == "slash" and player.kingdom == "wu" and Fk.all_card_types["stab__slash"] ~= nil and
      table.contains(player:getCardIds("h"), card.id) and hasLord(Fk:currentRoom())
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("stab__slash", card.suit, card.number)
  end,
})

-- 无视防具
zhaofu:addEffect(fk.TargetSpecified, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.kingdom == "wu" and data.card.trueName == "slash" and
      not data.to.dead and hasLord(player.room)
  end,
  on_refresh = function(self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

zhaofu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhaofu.name) and target.phase == Player.Finish and target.kingdom == "wu" and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, { skill_name = zhaofu.name, prompt = "#tj225__zhaofu-invoke::" .. target.id }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, zhaofu.name)
    if target.dead or target:getHandcardNum() <= target.hp or target:isNude() then return end
    local ids = room:askToCards(target, {
      min_num = 1, max_num = 1, include_equip = true,
      skill_name = zhaofu.name, prompt = "#tj225__zhaofu-put", cancelable = false,
    })
    room:moveCards({
      ids = ids, from = target, toArea = Card.DrawPile,
      moveReason = fk.ReasonPut, skillName = zhaofu.name, proposer = target,
    })
  end,
})

zhaofu:addAcquireEffect(function(self, player)
  for _, p in ipairs(player.room.alive_players) do p:filterHandcards() end
end)
zhaofu:addLoseEffect(function(self, player)
  for _, p in ipairs(player.room.alive_players) do p:filterHandcards() end
end)

return zhaofu
