
local chezheng = fk.CreateSkill{
  name = "mobile__chezheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__chezheng"] = "掣政",
  [":mobile__chezheng"] = "锁定技，出牌阶段结束时，若你本回合使用牌指定过的目标数："..
  "1.大于X，你弃置你与攻击范围内角色的各一张牌：2.小于等于X，你摸一张牌并回复1点体力（X为你的体力值）。",

  ["#mobile__chezheng-discard"] = "掣政：弃置 %dest 一张牌",

  ["$mobile__chezheng1"] = "朕倒要看看，这大吴是谁的江山！",
  ["$mobile__chezheng2"] = "只要朕还在，老贼休想稳坐一天！",
}

chezheng:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chezheng.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.from == player then
        n = n + #e.data.tos
      end
    end, Player.HistoryTurn)
    if n > player.hp then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = chezheng.name,
        prompt = "#mobile__chezheng-discard::"..player.id,
        cancelable = false,
      })
      if player.dead then return end
      local targets = table.filter(room:getAlivePlayers(false), function (p)
        return player:inMyAttackRange(p)
      end)
      for _, p in ipairs(targets) do
        if not p:isNude() then
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = chezheng.name,
            prompt = "#mobile__chezheng-discard::"..p.id,
          })
          room:throwCard(card, chezheng.name, p, player)
          if player.dead then return end
        end
      end
    else
      player:drawCards(1, chezheng.name)
      if not player.dead then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = chezheng.name,
        }
      end
    end
  end,
})

return chezheng
