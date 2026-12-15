-- General: 虞翻 (tj219__yufan) / Skill: 直言
-- original (move scanning adapted from yj/pkg/yj2013/skills/zongxuan.lua)
local U = require "packages.utility.utility"

local zhiyan = fk.CreateSkill {
  name = "tj219__zhiyan",
}

Fk:loadTranslationTable{
  ["tj219__zhiyan"] = "直言",
  [":tj219__zhiyan"] = "当你的牌因弃置而置入弃牌堆后，你可以执行下面任意项：1.令一名其他角色获得其中一张基本牌；2.令一名角色使用其中一张装备牌并回复一点体力；3.将其中的任意数量的锦囊牌蓄谋；",
  ["#tj219__zhiyan-basic"] = "直言：你可以令一名其他角色获得其中一张基本牌",
  ["#tj219__zhiyan-equip"] = "直言：你可以令一名角色使用其中一张装备牌并回复1点体力",
  ["#tj219__zhiyan-trick"] = "直言：你可以将其中任意张锦囊牌蓄谋",
}

---@param data MoveCardsData[]
local function zhiyanCards(player, data)
  local room = player.room
  local cards = {}
  for _, move in ipairs(data) do
    if move.from == player and move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
      for _, info in ipairs(move.moveInfo) do
        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
          table.contains(room.discard_pile, info.cardId) then
          table.insertIfNeed(cards, info.cardId)
        end
      end
    end
  end
  return cards
end

zhiyan:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhiyan.name) and #zhiyanCards(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, { skill_name = zhiyan.name }) then
      event:setCostData(self, { cards = zhiyanCards(player, data) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all = event:getCostData(self).cards
    local function remain(card_type)
      return table.filter(all, function(id)
        return table.contains(room.discard_pile, id) and Fk:getCardById(id).type == card_type
      end)
    end

    -- 1. a basic card to another player
    local basics = remain(Card.TypeBasic)
    if #basics > 0 and #room:getOtherPlayers(player, false) > 0 then
      local tos, ids = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1,
        max_card_num = 1,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        pattern = tostring(Exppattern{ id = basics }),
        expand_pile = basics,
        skill_name = zhiyan.name,
        prompt = "#tj219__zhiyan-basic",
        cancelable = true,
      })
      if #tos > 0 and #ids > 0 then
        room:obtainCard(tos[1], ids, true, fk.ReasonJustMove, player, zhiyan.name)
      end
    end
    if player.dead then return end

    -- 2. somebody uses an equip card and recovers
    local equips = remain(Card.TypeEquip)
    if #equips > 0 then
      local targets = table.filter(room.alive_players, function(p)
        return table.find(equips, function(id)
          return p:canUseTo(Fk:getCardById(id), p)
        end) ~= nil
      end)
      if #targets > 0 then
        local tos, ids = room:askToChooseCardsAndPlayers(player, {
          min_card_num = 1,
          max_card_num = 1,
          min_num = 1,
          max_num = 1,
          targets = targets,
          pattern = tostring(Exppattern{ id = equips }),
          expand_pile = equips,
          skill_name = zhiyan.name,
          prompt = "#tj219__zhiyan-equip",
          cancelable = true,
        })
        if #tos > 0 and #ids > 0 then
          local to = tos[1]
          local card = Fk:getCardById(ids[1])
          if to:canUseTo(card, to) then
            room:useCard{
              from = to,
              tos = { to },
              card = card,
            }
          end
          if not to.dead and to:isWounded() then
            room:recover{
              who = to,
              num = 1,
              recoverBy = player,
              skillName = zhiyan.name,
            }
          end
        end
      end
    end
    if player.dead then return end

    -- 3. premeditate any number of trick cards
    local tricks = remain(Card.TypeTrick)
    if #tricks > 0 and not player:isJudgeAreaSealed() then
      local ids = room:askToCards(player, {
        min_num = 1,
        max_num = #tricks,
        include_equip = false,
        pattern = tostring(Exppattern{ id = tricks }),
        expand_pile = tricks,
        skill_name = zhiyan.name,
        prompt = "#tj219__zhiyan-trick",
        cancelable = true,
      })
      for _, id in ipairs(ids) do
        if player.dead or player:isJudgeAreaSealed() then break end
        if table.contains(room.discard_pile, id) then
          U.premeditate(player, id, zhiyan.name, player)
        end
      end
    end
  end,
})

zhiyan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

-- 基本牌：交给友方（桃/酒优先）；装备牌：给能用它的友方（已受伤的优先，含自己）
local function zhiyanPlan(ai)
  if ai.mem.tj219__zhiyan ~= nil then return ai.mem.tj219__zhiyan end
  local plan = false
  local cards = ai:getEnabledCards()
  local friends = table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
  if (ai.data[2] or ""):find("basic") then
    ai:sortCards(cards, "keep_value", true)
    table.sort(friends, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    if #cards > 0 and #friends > 0 then plan = { friends[1], { cards[1] } } end
  else
    table.sort(friends, function(a, b) return (a:isWounded() and 1 or 0) > (b:isWounded() and 1 or 0) end)
    for _, p in ipairs(friends) do
      local id = table.find(cards, function(c)
        local card = Fk:getCardById(c)
        return p:canUseTo(card, p) and #p:getEquipments(card.sub_type) == 0
      end)
      if id then plan = { p, { id } } break end
    end
  end
  ai.mem.tj219__zhiyan = plan
  return plan
end
zhiyan:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = zhiyanPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = zhiyanPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
-- 锦囊牌：全部蓄谋
zhiyan:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    return ai:getEnabledCards(), 1
  end,
})

return zhiyan
