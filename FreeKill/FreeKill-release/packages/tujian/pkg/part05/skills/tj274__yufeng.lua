-- General: 界袁绍 (tj274__jieyuanshao) / Skill: 玉锋
-- 游戏开始部分 adapted from ol/pkg/ol_mou/skills/yufeng.lua (GPL-3.0)，【思召剑】用 OL 衍生牌 sizhao_sword；其余原创。
-- 判断：
--   * 「所有角色的区域内均没有」：思召剑已销毁，或在牌堆 / 弃牌堆 / 处理区；
--   * 重铸一张武器牌后，将思召剑（无论原来在哪）置于一名角色的装备区（替换其原武器）。
local yufeng = fk.CreateSkill {
  name = "tj274__yufeng",
}

Fk:loadTranslationTable{
  ["tj274__yufeng"] = "玉锋",
  [":tj274__yufeng"] = "游戏开始时，将【思召剑】置于你的装备区。当【思召剑】离开一名武将的装备区时，你可以将其销毁。出牌阶段限一次，若所有角色的区域内均没有【思召剑】，你可以重铸一张武器牌，然后将【思召剑】置于一名角色的装备区。",

  ["#tj274__yufeng"] = "玉锋：重铸一张武器牌，然后将【思召剑】置于一名角色的装备区",
  ["#tj274__yufeng-destroy"] = "玉锋：是否销毁离开装备区的【思召剑】？",
}

local function swordId(room)
  if not Fk.all_card_types["sizhao_sword"] then return nil end
  return room:prepareDeriveCards({ { "sizhao_sword", Card.Diamond, 6 } }, "yufeng_derivecards")[1]
end

local function onBoard(room, id)
  local area = room:getCardArea(id)
  return area == Card.PlayerHand or area == Card.PlayerEquip or area == Card.PlayerJudge or area == Card.PlayerSpecial
end

yufeng:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(yufeng.name) then return false end
    local id = swordId(player.room)
    return id and not onBoard(player.room, id) and player:hasEmptyEquipSlot(Card.SubtypeWeapon)
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardIntoEquip(player, swordId(player.room), yufeng.name, false, player)
  end,
})

yufeng:addEffect(fk.AfterCardsMove, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(yufeng.name) then return false end
    local id = swordId(player.room)
    if not id then return false end
    for _, move in ipairs(data) do
      if move.toArea ~= Card.Void then
        for _, info in ipairs(move.moveInfo) do
          if info.cardId == id and info.fromArea == Card.PlayerEquip and player.room:getCardArea(id) ~= Card.PlayerEquip then
            return true
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = yufeng.name, prompt = "#tj274__yufeng-destroy" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(swordId(room), Card.Void, nil, fk.ReasonJustMove, yufeng.name, nil, true)
  end,
})

yufeng:addEffect("active", {
  anim_type = "support",
  prompt = "#tj274__yufeng",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    if player:usedSkillTimes(yufeng.name, Player.HistoryPhase) > 0 then return false end
    local id = swordId(Fk:currentRoom())
    return id and not onBoard(Fk:currentRoom(), id)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).sub_type == Card.SubtypeWeapon
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and #to_select:getAvailableEquipSlots(Card.SubtypeWeapon) > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:recastCard(effect.cards, player, yufeng.name)
    local to = effect.tos[1]
    local id = swordId(room)
    if to.dead or not id or onBoard(room, id) then return end
    room:moveCardIntoEquip(to, id, yufeng.name, true, player)
  end,
})

-- AI：思召剑离开装备区后，除非落到队友手里，否则销毁（销毁后可用出牌阶段的效果重新放置）。
yufeng:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isFriend(p) and table.find(p:getCardIds("h"), function(id)
        return Fk:getCardById(id).name == "sizhao_sword"
      end) then
        return false
      end
    end
    return true
  end,
})

-- 出牌阶段：重铸一张武器（优先手牌里的），思召剑放到自己或没有武器的队友装备区。
yufeng:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    local player = ai.player
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    table.sort(cards, function(a, b)
      local ha = table.contains(player:getCardIds("h"), a) and 0 or 1
      local hb = table.contains(player:getCardIds("h"), b) and 0 or 1
      return ha < hb
    end)
    ai:selectCard(cards[1], true)
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p == player then to = p break end
      if ai:isFriend(p) and not to and #p:getEquipments(Card.SubtypeWeapon) == 0 then to = p end
    end
    ai:selectCard(cards[1], false)
    if not to then return end
    return { { cards[1] }, { to } }, 80
  end,
})

return yufeng
