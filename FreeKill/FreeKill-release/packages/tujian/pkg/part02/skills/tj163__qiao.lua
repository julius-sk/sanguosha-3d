-- General: 宗预 (tj163__zongyu) / Skill: 气傲 (tj163__qiao)
-- adapted from tenyear/pkg/tenyear_huicui/skills/qiao.lua (FreeKill community package, GPL-3.0)
local tj163__qiao = fk.CreateSkill {
  name = "tj163__qiao",
}

Fk:loadTranslationTable{
  ["tj163__qiao"] = "气傲",
  [":tj163__qiao"] = "每回合限两次，当你成为其他角色使用牌的目标后，你可以弃置该角色的一张牌，然后你弃置一张牌。",

  ["#tj163__qiao-invoke"] = "气傲：你可以弃置 %dest 一张牌，然后你弃置一张牌",

}

tj163__qiao:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj163__qiao.name) and
      data.from ~= player and not data.from:isNude() and
      player:usedSkillTimes(tj163__qiao.name, Player.HistoryTurn) < 2
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj163__qiao.name,
      prompt = "#tj163__qiao-invoke::" .. data.from.id,
    }) then
      event:setCostData(self, {tos = {data.from}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.from,
      flag = "he",
      skill_name = tj163__qiao.name,
    })
    room:throwCard(id, tj163__qiao.name, data.from, player)
    if not player.dead then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tj163__qiao.name,
        cancelable = false,
      })
    end
  end,
})

-- AI: only against enemies, and not when it would cost my last card (1-for-1 trade)
tj163__qiao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local from = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not (from and ai:isEnemy(from)) then return false end
    local mine = #ai.player:getCardIds("he")
    return mine == 0 or mine >= 2
  end,
})
-- AI: discard my least valuable card
tj163__qiao:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 0
  end,
})

return tj163__qiao
