-- General: 谋诸葛瞻 (tj160__mouzhugezhan) / Skill: 负荫
-- adapted from offline_new/pkg/shzj/skills/fuyin.lua (second clause is original)
local fuyin = fk.CreateSkill {
  name = "tj160__fuyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj160__fuyin"] = "负荫",
  [":tj160__fuyin"] = "锁定技，你的手牌上限+X（X为蜀势力角色数）；当你成为伤害牌的目标时：若此伤害牌为本回合指定你为唯一目标的第一张伤害牌，则你取消之；每轮限一次，若你的体力值小于使用者，你获得一点护甲并令使用者将手牌调整至体力上限且本回合不能再使用同名伤害牌。",

  ["@tj160__fuyin_ban-turn"] = "负荫",
}

local function firstClause(player, data)
  return #data.use.tos == 1 and data.use.tos[1] == player and player:getMark("tj160__fuyin_first-turn") == 0
end

local function secondClause(player, data)
  return player:getMark("tj160__fuyin_used-round") == 0 and data.from and not data.from.dead and
    player.hp < data.from.hp
end

fuyin:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyin.name) and data.card.is_damage_card and
      (firstClause(player, data) or secondClause(player, data))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local first, second = firstClause(player, data), secondClause(player, data)
    if second then
      room:setPlayerMark(player, "tj160__fuyin_used-round", 1)
      room:changeShield(player, 1)
      if from and not from.dead then
        local n = from.maxHp - from:getHandcardNum()
        if n > 0 then
          from:drawCards(n, fuyin.name)
        elseif n < 0 then
          room:askToDiscard(from, {
            min_num = -n,
            max_num = -n,
            include_equip = false,
            skill_name = fuyin.name,
            cancelable = false,
          })
        end
        if not from.dead then
          room:addTableMarkIfNeed(from, "@tj160__fuyin_ban-turn", data.card.trueName)
        end
      end
    end
    if first then
      room:setPlayerMark(player, "tj160__fuyin_first-turn", 1)
      data:cancelCurrentTarget()
    end
  end,
})

-- a damage card that targets only you still counts as "the first one" even if 负荫 could not trigger
fuyin:addEffect(fk.TargetConfirmed, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyin.name, true) and data.card.is_damage_card and
      #data.use.tos == 1 and player:getMark("tj160__fuyin_first-turn") == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj160__fuyin_first-turn", 1)
  end,
})

fuyin:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(fuyin.name) then
      return #table.filter(Fk:currentRoom().alive_players, function (p)
        return p.kingdom == "shu"
      end)
    end
  end,
})

fuyin:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and card.is_damage_card and
      table.contains(player:getTableMark("@tj160__fuyin_ban-turn"), card.trueName)
  end,
})

return fuyin
