-- General: 孙綝 (tj266__sunchen) / Skill: 作威 (tj266__zuowei)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zuowei.lua (FreeKill community package, GPL-3.0)
local tj266__zuowei = fk.CreateSkill {
  name = "tj266__zuowei",
}

Fk:loadTranslationTable{
  ["tj266__zuowei"] = "作威",
  [":tj266__zuowei"] = "当你使用牌时，若你的手牌数：大于X，你可以令此牌不能被响应；等于X，你可以对一名其他角色造成1点伤害；小于X，你可以摸2张牌，然后本回合此选项失效（X为你装备区的牌数量且至少为1）。",

  ["#tj266__zuowei-invoke"] = "作威：你可以令此%arg不可响应",
  ["#tj266__zuowei-damage"] = "作威：你可以对一名其他角色造成1点伤害",
  ["#tj266__zuowei-draw"] = "作威：你可以摸两张牌，然后本回合此项无效",

}

tj266__zuowei:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj266__zuowei.name) then
      local n = player:getHandcardNum() - math.max(#player:getCardIds("e"), 1)
      if n > 0 then
        return true
      elseif n == 0 then
        return #player.room:getOtherPlayers(player, false) > 0
      elseif n < 0 then
        return player:getMark("tj266__zuowei-turn") == 0
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = player:getHandcardNum() - math.max(#player:getCardIds("e"), 1)
    if n > 0 then
      if room:askToSkillInvoke(player, {
        skill_name = tj266__zuowei.name,
        prompt = "#tj266__zuowei-invoke:::" .. data.card:toLogString()
      }) then
        event:setCostData(self, { choice = "disresponsive" })
        return true
      end
    elseif n == 0 then
      local to = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        prompt = "#tj266__zuowei-damage",
        skill_name = tj266__zuowei.name,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to, choice = "damage" })
        return true
      end
    elseif n < 0 then
      if room:askToSkillInvoke(player, {
        skill_name = tj266__zuowei.name,
        prompt = "#tj266__zuowei-draw",
      }) then
        event:setCostData(self, { choice = "draw" })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(tj266__zuowei.name)
    local choice =  event:getCostData(self).choice
    if choice == "disresponsive" then
      room:notifySkillInvoked(player, tj266__zuowei.name, "offensive")
      data.disresponsiveList = table.simpleClone(room.players)
    elseif choice == "damage" then
      room:notifySkillInvoked(player, tj266__zuowei.name, "offensive")
      room:damage{
        from = player,
        to = event:getCostData(self).tos[1],
        damage = 1,
        skillName = tj266__zuowei.name,
      }
    elseif choice == "draw" then
      room:notifySkillInvoked(player, tj266__zuowei.name, "drawcard")
      room:setPlayerMark(player, "tj266__zuowei-turn", 1)
      player:drawCards(2, tj266__zuowei.name)
    end
  end,
})

-- AI: "unrespondable" and "draw two" cost nothing
tj266__zuowei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- AI: 1 damage to the enemy where it is worth the most
tj266__zuowei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
      end,
    }
  end,
})

return tj266__zuowei
