-- General: 马腾 (tj287__mateng)
-- Skill: 雄异 (tj287__xiongyi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiongyi.lua (GPL-3.0)
local xiongyi = fk.CreateSkill {
  name = "tj287__xiongyi",
  tags = { Skill.Limited },
  related_skills = { "tj287__tieqi" },
}

Fk:loadTranslationTable{
  ["tj287__xiongyi"] = "雄异",
  [":tj287__xiongyi"] = "限定技，出牌阶段，你可以与一名其他角色各摸三张牌并令你或其获得“铁骑”。若你的体力值全场最小，你回复1点体力。然后当你脱离濒死状态后，你复原此技能且删去回复体力的效果。",

  ["#tj287__xiongyi"] = "雄异：选择一名其他角色，与其各摸三张牌，并令你或其获得“铁骑”！",
  ["#tj287__xiongyi-tieqi"] = "雄异：令你或 %dest 获得“铁骑”",
}

xiongyi:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj287__xiongyi",
  target_num = 1,
  card_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(xiongyi.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    player:drawCards(3, xiongyi.name)
    if not target.dead then
      target:drawCards(3, xiongyi.name)
    end
    if player.dead then return end
    local candidates = table.filter({ player, target }, function (p)
      return not p.dead and not p:hasSkill("tj287__tieqi", true)
    end)
    if #candidates > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = candidates,
        skill_name = xiongyi.name,
        prompt = "#tj287__xiongyi-tieqi::" .. target.id,
        cancelable = false,
      })
      if #to > 0 then
        room:handleAddLoseSkills(to[1], "tj287__tieqi")
      end
    end
    if player:isWounded() and not player.dead and player:getMark(xiongyi.name) == 0 and
      table.every(room:getOtherPlayers(player, false), function (p)
        return p.hp >= player.hp
      end) then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = xiongyi.name,
      }
    end
  end,
})

xiongyi:addEffect(fk.AfterDying, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not player.dead and player:usedSkillTimes(xiongyi.name, Player.HistoryGame) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(xiongyi.name, 0, Player.HistoryGame)
    player.room:setPlayerMark(player, xiongyi.name, 1)
  end,
})

-- AI：和手牌最少的队友各摸三张（没有队友不发动）；“铁骑”给自己（自己已有就给对方）。
xiongyi:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { {}, { best } }, 300 end
  end,
})
xiongyi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if table.contains(targets, ai.player) then return { ai.player }, 1 end
    return { targets[1] }, 1
  end,
})

return xiongyi
