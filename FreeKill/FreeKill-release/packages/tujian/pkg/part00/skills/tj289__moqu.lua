-- General: 魔华雄 (tj289__mohuaxiong)
-- Skill: 魔躯 (tj289__moqu)
-- adapted from ol/pkg/ol_other/skills/moqu.lua (GPL-3.0)
local moqu = fk.CreateSkill {
  name = "tj289__moqu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj289__moqu"] = "魔躯",
  [":tj289__moqu"] = "锁定技，每名角色的回合结束时，若你的手牌数不大于当前体力值，你摸一张牌。当你的手牌数大于你的当前体力值时，你弃置三张手牌然后回复一点体力（不足则全弃）。你的回合内，若有角色使用牌指定你为目标后，则你使用牌额外指定其为目标。",

  ["@@tj289__moqu-turn"] = "魔躯",
}

moqu:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(moqu.name) and player:getHandcardNum() <= player.hp
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, moqu.name)
  end,
})

-- whenever your hand size comes to exceed your hp: discard three hand cards, then recover 1
local excess_spec = {
  anim_type = "negative",
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:askToDiscard(player, {
      min_num = 3,
      max_num = 3,
      include_equip = false,
      skill_name = moqu.name,
      cancelable = false,
    })
    if not player.dead and player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = moqu.name,
      }
    end
  end,
}

moqu:addEffect(fk.AfterCardsMove, {
  anim_type = excess_spec.anim_type,
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(moqu.name) and player.hp > 0 and player:getHandcardNum() > player.hp then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_use = excess_spec.on_use,
})

moqu:addEffect(fk.HpChanged, {
  anim_type = excess_spec.anim_type,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(moqu.name) and data.num < 0 and
      player.hp > 0 and player:getHandcardNum() > player.hp
  end,
  on_use = excess_spec.on_use,
})

-- during your turn: whoever targets you with a card becomes an extra target of the cards you use
moqu:addEffect(fk.TargetConfirmed, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(moqu.name) and player.room.current == player and
      data.from ~= player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "tj289__moqu-turn", data.from.id)
    room:setPlayerMark(data.from, "@@tj289__moqu-turn", 1)
  end,
})

moqu:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(moqu.name) and player.room.current == player and
      #player:getTableMark("tj289__moqu-turn") > 0 then
      return table.find(data:getExtraTargets({ bypass_distances = true }), function (p)
        return table.contains(player:getTableMark("tj289__moqu-turn"), p.id)
      end)
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local tos = table.filter(data:getExtraTargets({ bypass_distances = true }), function (p)
      return table.contains(player:getTableMark("tj289__moqu-turn"), p.id)
    end)
    for _, p in ipairs(tos) do
      room:doIndicate(player, { p })
      data:addTarget(p)
    end
  end,
})

return moqu
