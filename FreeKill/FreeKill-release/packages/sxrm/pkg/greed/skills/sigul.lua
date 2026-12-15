
local sigul = fk.CreateSkill {
  name = "sigul",
  add_skills = { "#occupy_equip_skill" },
}

Fk:loadTranslationTable{
  ["sigul"] = "饲骨",
  [":sigul"] = "出牌阶段限一次，你可以令一名男性角色<a href='occupy_equip'>占有</a>你装备区，"..
  "然后你获得并分配其至多X张牌（X为你装备区内的花色数）。",

  ["#sigul"] = "饲骨：令一名男性角色占有你的装备区，你获得并分配其牌",
  ["#sigul-prey"] = "饲骨：获得 %dest %arg张牌",
  ["#sigul-give"] = "饲骨：你可以分配这些牌",
}

sigul:addEffect("active", {
  anim_type = "control",
  prompt = "#sigul",
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(sigul.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:isMale() and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(player, "@[chara]occupy_equip", target.id)
    if target:isNude() then return end
    local suits = {}
    for _, id in ipairs(player:getCardIds("e")) do
      table.insertIfNeed(suits, Fk:getCardById(id).suit)
    end
    table.removeOne(suits, Card.NoSuit)
    if #suits > 0 then
      local cards = room:askToChooseCards(player, {
        target = target,
        min = #suits,
        max = #suits,
        flag = "he",
        skill_name = sigul.name,
        prompt = "#sigul-prey::"..target.id..":"..#suits,
      })
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, sigul.name, nil, false, player)
      cards = table.filter(cards, function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
      if #cards > 0 then
        room:askToYiji(player, {
          cards = cards,
          targets = room:getOtherPlayers(player, false),
          skill_name = sigul.name,
          min_num = 0,
          max_num = #cards,
          prompt = "#sigul-give",
        })
      end
    end
  end,
})

return sigul
