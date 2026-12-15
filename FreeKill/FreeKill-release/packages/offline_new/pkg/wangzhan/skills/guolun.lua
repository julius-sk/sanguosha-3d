
local guolun = fk.CreateSkill {
  name = "wzzz__guolun",
}

Fk:loadTranslationTable{
  ["wzzz__guolun"] = "过论",
  [":wzzz__guolun"] = "出牌阶段限一次，你可以展示一名其他角色的一张手牌。若如此做，你可以展示一张手牌交换之，然后你可以选择一项："..
  "1.令展示牌点数较小的角色摸一张牌；2.令展示牌点数较大的角色回复1点体力。",

  ["#wzzz__guolun"] = "过论：展示一名角色的一张手牌，然后你可以展示一张手牌与其交换",
  ["#wzzz__guolun-ask"] = "过论：你可以展示一张牌并交换双方的牌（对方点数为%arg）",
  ["wzzz__guolun_draw"] = "%dest摸一张牌",
  ["wzzz__guolun_recover"] = "%dest回复1点体力",

  ["$wzzz__guolun1"] = "表虽言过其实，实则引人向善。",
  ["$wzzz__guolun2"] = "吾与卿之才干，孰高孰低？",
}

guolun:addEffect("active", {
  anim_type = "control",
  prompt = "#wzzz__guolun",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(guolun.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id1 = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = guolun.name
    })
    local n1 = Fk:getCardById(id1).number
    target:showCards(id1)
    if not target.dead and not player:isNude() and table.contains(target:getCardIds("h"), id1) then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = guolun.name,
        cancelable = true,
        prompt = "#wzzz__guolun-ask:::"..n1
      })
      if #card > 0 then
        local id2 = card[1]
        local n2 = Fk:getCardById(id2).number
        player:showCards(id2)
        if player.dead or target.dead or
          not table.contains(player:getCardIds("h"), id2) or
          not table.contains(target:getCardIds("h"), id1) then return end
        room:swapCards(player, {
          {player, { id2 }},
          {target, { id1 }},
        }, guolun.name)
        if n1 ~= n2 and not player.dead then
          local choices = {}
          local p1, p2 = target, player
          if n1 > n2 then
            p1, p2 = player, target
          end
          if not p1.dead then
            table.insert(choices, "wzzz__guolun_draw::"..p1.id)
          end
          if not p2.dead and p2:isWounded() then
            table.insert(choices, "wzzz__guolun_recover::"..p2.id)
          end
          local choice = room:askToChoice(player, {
            skill_name = guolun.name,
            choices = choices,
            cancelable = true,
          })
          if choice:startsWith("wzzz__guolun_draw") then
            p1:drawCards(1, guolun.name)
          elseif choice:startsWith("wzzz__guolun_recover") then
            room:recover{
              who = p2,
              num = 1,
              recoverBy = player,
              skillName = guolun.name,
            }
          end
        end
      end
    end
  end,
})

return guolun
