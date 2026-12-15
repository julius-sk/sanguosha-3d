
local gonglve = fk.CreateSkill {
  name = "gonglve",
}

Fk:loadTranslationTable{
  ["gonglve"] = "共略",
  [":gonglve"] = "出牌阶段限一次，你可以选择一名手牌数与你不同的角色，令手牌数较少的一方摸至与另一方相同（至多摸五张）。"..
  "若如此做，因此摸牌的角色可以将一张手牌当未摸牌的一方手牌中的一张基本牌或普通锦囊牌使用（无距离次数限制），"..
  "且未摸牌的一方下次于出牌阶段摸牌时，摸牌数翻倍（至多多摸五张）直到其出牌阶段结束。",

  ["#gonglve"] = "共略：选择一名手牌数不同的角色，较少的一方摸牌至与另一方相同",
  ["#gonglve-use"] = "共略：你可以将一张手牌当 %dest 手牌中的一张牌使用（无距离次数限制）",
  ["@@gonglve"] = "共略",

  ["$gonglve1"] = "",
  ["$gonglve2"] = "",
}

gonglve:addEffect("active", {
  anim_type = "support",
  prompt = "#gonglve",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(gonglve.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:getHandcardNum() ~= player:getHandcardNum()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local from, to = player, target
    if player:getHandcardNum() > target:getHandcardNum() then
      from, to = target, player
    end
    from:drawCards(math.min(to:getHandcardNum() - from:getHandcardNum(), 5), gonglve.name)
    if #from:getHandlyIds() > 0 then
      local names = {}
      for _, id in ipairs(to:getCardIds("h")) do
        local card = Fk:getCardById(id)
        if card.type == Card.TypeBasic or card:isCommonTrick() then
          table.insertIfNeed(names, card.name)
        end
      end
      room:askToUseVirtualCard(from, {
        name = names,
        skill_name = gonglve.name,
        prompt = "#gonglve-use::"..to.id,
        cancelable = true,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          extraUse = true,
        },
        card_filter = {
          n = 1,
          cards = from:getHandlyIds(),
        },
      })
    end
    if not to.dead then
      room:setPlayerMark(to, "@@gonglve", 1)
    end
  end,
})

gonglve:addEffect(fk.BeforeDrawCard, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@gonglve") > 0 and
      player.phase == Player.Play and data.num > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@gonglve", 0)
    data.num = data.num + math.min(data.num, 5)
  end,
})

gonglve:addEffect(fk.EventPhaseEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@gonglve", 0)
  end,
})

return gonglve
