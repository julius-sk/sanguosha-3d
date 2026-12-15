-- General: tj262__panshu (潘淑)  Skill: 燕尔
-- adapted from tenyear/pkg/tenyear_huicui/skills/yaner.lua (FreeKill community package, GPL-3.0)

local tj262__yaner = fk.CreateSkill {
  name = "tj262__yaner",
}

Fk:loadTranslationTable{
  ["tj262__yaner"] = "燕尔",
  [":tj262__yaner"] = "每回合限一次，当其他角色于其出牌阶段内失去最后的手牌时，你可以与其各摸两张牌。若你/其以此法摸到的牌类别相同，你/其依次确认对方手牌并可以交给对方任意张牌。",

  ["#tj262__yaner-invoke"] = "燕尔：你可以与 %dest 各摸两张牌",
  ["#tj262__yaner-give"] = "燕尔：你可以将任意张牌交给 %dest",

}

tj262__yaner:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj262__yaner.name) and player:usedSkillTimes(tj262__yaner.name, Player.HistoryTurn) == 0 then
      local current = player.room.current
      if current ~= player and not current.dead and current.phase == Player.Play and current:isKongcheng() then
        for _, move in ipairs(data) do
          if move.from == current then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj262__yaner.name,
      prompt = "#tj262__yaner-invoke::"..room.current.id,
    }) then
      event:setCostData(self, {tos = {room.current}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room.current
    local function sameType(cards)
      return #cards == 2 and Fk:getCardById(cards[1]).type == Fk:getCardById(cards[2]).type
    end
    -- 观看对方手牌，然后可以交给对方任意张牌
    local function viewAndGive(from, dest)
      if from.dead or dest.dead then return end
      if not dest:isKongcheng() then
        room:viewCards(from, { cards = dest:getCardIds("h"), skill_name = tj262__yaner.name })
      end
      if from:isNude() then return end
      local ids = room:askToCards(from, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        skill_name = tj262__yaner.name,
        prompt = "#tj262__yaner-give::" .. dest.id,
        cancelable = true,
      })
      if #ids > 0 then
        room:moveCardTo(ids, Card.PlayerHand, dest, fk.ReasonGive, tj262__yaner.name, nil, false, from)
      end
    end
    local mine = player:drawCards(2, tj262__yaner.name)
    local theirs = to.dead and {} or to:drawCards(2, tj262__yaner.name)
    if sameType(mine) then
      viewAndGive(player, to)
    end
    if sameType(theirs) then
      viewAndGive(to, player)
    end
  end,
})

-- 只和友方一起摸牌；“交给对方任意张牌”留给默认（不给）
tj262__yaner:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3] or ""))
    return to ~= nil and ai:isFriend(to)
  end,
})

return tj262__yaner
