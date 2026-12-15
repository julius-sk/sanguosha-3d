-- General: 界沮授 (tj303__jiejushou) / Skill: 矢北
-- adapted from yj/pkg/yj2014/skills/shibei.lua (FreeKill community package, GPL-3.0)
local shibei = fk.CreateSkill {
  name = "tj303__shibei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj303__shibei"] = "矢北",
  [":tj303__shibei"] = "锁定技，你每回合第奇数次受到伤害后，回复1点体力，每回合第偶数次受到伤害后，你失去1点体力。当你脱离濒死时，你升级“渐营”（基本牌修改为即时牌且每回合限体力上限次）。每个回合结束时，你摸你体力变化次数",
  ["#tj303__shibei_upgrade"] = "%from 的“渐营”已升级",
}

shibei:addEffect(fk.Damaged, {
  mute = true,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(shibei.name)
    if data.isVirtualDMG then return end
    local n = #room.logic:getActualDamageEvents(999, function(e)
      return e.data.to == player
    end, Player.HistoryTurn)
    if n == 0 then n = 1 end
    if n % 2 == 1 then
      room:notifySkillInvoked(player, shibei.name, "defensive")
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = shibei.name,
        }
      end
    else
      room:notifySkillInvoked(player, shibei.name, "negative")
      room:loseHp(player, 1, shibei.name)
    end
  end,
})

-- leaving the dying state upgrades jianying
shibei:addEffect(fk.AfterDying, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shibei.name) and not player.dead and
      player:getMark("tj303__jianying_upgrade") == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj303__jianying_upgrade", 1)
    room:sendLog{ type = "#tj303__shibei_upgrade", from = player.id, toast = true }
  end,
})

shibei:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(shibei.name) then return false end
    return #player.room.logic:getEventsOfScope(GameEvent.ChangeHp, 1, function(e)
      return e.data.who == player and e.data.num ~= 0 and not e.data.prevented
    end, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    local n = #player.room.logic:getEventsOfScope(GameEvent.ChangeHp, 999, function(e)
      return e.data.who == player and e.data.num ~= 0 and not e.data.prevented
    end, Player.HistoryTurn)
    if n > 0 then
      player:drawCards(n, shibei.name)
    end
  end,
})

return shibei
