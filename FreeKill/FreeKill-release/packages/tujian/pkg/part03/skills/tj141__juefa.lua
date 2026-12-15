-- General: tj141__xingxiahouba (星夏侯霸)  Skill: 绝伐
-- adapted from tenyear/pkg/tenyear_star/skills/juefa.lua (FreeKill community package, GPL-3.0)


local tj141__juefa = fk.CreateSkill {
  name = "tj141__juefa",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj141__juefa"] = "绝伐",
  [":tj141__juefa"] = "限定技，出牌阶段或当你受到伤害后，你可以将“维谷”中“移动场上一张牌”改为“对一名角色造成2点伤害”直到你的下个回合结束。若如此做，当你于此期间内通过“维谷”杀死角色后，你将手牌和体力值调整至体力上限；若此效果结束时你于此期间内未杀死过角色，此技能视为未发动过。",

  ["#tj141__juefa"] = "绝伐：令“维谷”可以造成2点伤害直到你下回合结束",
  ["#tj141__juefa-invoke"] = "绝伐：是否令“维谷”可以造成2点伤害直到你下回合结束？",
  ["@@tj141__juefa"] = "绝伐",

}

tj141__juefa:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj141__juefa",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj141__juefa.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
    if turn_event then
      room:setPlayerMark(effect.from, "@@tj141__juefa", turn_event.id)
    else
      room:setPlayerMark(effect.from, "@@tj141__juefa", 1)
    end
  end,
})

-- 牌面比官方多出的时机：当你受到伤害后也可以发动
tj141__juefa:addEffect(fk.Damaged, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj141__juefa.name) and
      player:usedSkillTimes(tj141__juefa.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj141__juefa.name,
      prompt = "#tj141__juefa-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
    room:setPlayerMark(player, "@@tj141__juefa", turn_event and turn_event.id or 1)
  end,
})

tj141__juefa:addEffect(fk.Deathed, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return data.killer == player and player:getMark("@@tj141__juefa") > 0 and
      data.damage and data.damage.skillName == "tj141__weigu"
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(tj141__juefa.name)
    room:notifySkillInvoked(player, self.name, "drawcard")
    if player.maxHp > player:getHandcardNum() then
      player:drawCards(player.maxHp - player:getHandcardNum(), tj141__juefa.name)
      if player.dead then return end
    end
    if player:isWounded() then
      room:recover{
        who = player,
        num = player:getLostHp(),
        recoverBy = player,
        skillName = tj141__juefa.name,
      }
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return data.killer == player and player:getMark("@@tj141__juefa") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, tj141__juefa.name, 1)
  end,
})

tj141__juefa:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj141__juefa") ~= 0 and
      player:getMark("@@tj141__juefa") ~= player.room.logic:getCurrentEvent().id
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj141__juefa", 0)
    if player:getMark(tj141__juefa.name) > 0 then
      room:setPlayerMark(player, tj141__juefa.name, 0)
    else
      -- 牌面：期间未杀死过角色，则此技能视为未发动过（官方是失去所有体力）
      player:setSkillUseHistory(tj141__juefa.name, 0, Player.HistoryGame)
    end
  end,
})

-- 没杀到人会复原，几乎没有代价：有敌人体力 <= 2 时开启（出牌阶段 / 受伤后）
local function juefaWorth(ai)
  return table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) and p.hp + p.shield <= 2 end) ~= nil
end
tj141__juefa:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    if ai.player:getMark("@@tj141__juefa") ~= 0 or not juefaWorth(ai) then return nil end
    return { {}, {} }, 50
  end,
})
tj141__juefa:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return ai.player:getMark("@@tj141__juefa") == 0 and juefaWorth(ai)
  end,
})

return tj141__juefa
