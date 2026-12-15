
local weizhu = fk.CreateSkill{
  name = "mini__weizhu",
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) ~= 0 then
      local str = "1"
      for _, n in ipairs(player:getTableMark(self.name)) do
        str = str.."、"..n
      end
      return "mini__weizhu_inner:"..str
    end
  end,
}

Fk:loadTranslationTable{
  ["mini__weizhu"] = "威著",
  [":mini__weizhu"] = "出牌阶段限一次，或当你受到伤害后，你可以获得一张牌名字数为1的牌。",

  [":mini__weizhu_inner"] = "出牌阶段限一次，或当你受到伤害后，你可以获得牌名字数为{1}的牌各一张。",

  ["#mini__weizhu"] = "威著：你可以获得对应牌名字数的牌",

  ["$mini__weizhu1"] = "",
  ["$mini__weizhu2"] = "",
}

weizhu:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#mini__weizhu",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedEffectTimes(weizhu.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local nums = table.map(player:getTableMark(weizhu.name), function (n)
      return tostring(n)
    end)
    table.insert(nums, "1")
    local cards = {}
    for _, id in ipairs(room.draw_pile) do
      local n = tostring(Fk:getCardById(id):getNameLength())
      if table.contains(nums, n) then
        cards[n] = cards[n] or {}
        table.insert(cards[n], id)
      end
    end
    local ids = {}
    for _, n in ipairs(nums) do
      if cards[n] then
        room:shuffleTable(cards[n])
        table.insert(ids, cards[n][1])
        table.remove(cards[n], 1)
      end
    end
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, weizhu.name, nil, false, player)
    end
  end,
})

weizhu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = weizhu.name,
      prompt = "#mini__weizhu",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skill = Fk.skills[weizhu.name]
    skill:onUse(room, {
      from = player,
    })
  end,
})

return weizhu
