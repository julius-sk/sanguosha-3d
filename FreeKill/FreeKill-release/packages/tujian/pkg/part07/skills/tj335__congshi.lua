-- General: 陈珪 (tj335__chengui) / Skill: 从势 (tj335__congshi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/congshi.lua (FreeKill community package, GPL-3.0)
local tj335__congshi = fk.CreateSkill {
  name = "tj335__congshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj335__congshi"] = "从势",
  [":tj335__congshi"] = "锁定技，一名角色使用一张装备牌后，若其装备区里的牌是全场最多的，你摸一张牌。当你的牌因弃置而置入弃牌堆后，你将其交给你的上家或下家。",
  ["#tj335__congshi-choose"] = "从势：将被弃置的牌交给上家或下家",

}

tj335__congshi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj335__congshi.name) and
      data.card.type == Card.TypeEquip and not target.dead and
      table.every(player.room.alive_players, function(p)
        return #target:getCardIds("e") >= #p:getCardIds("e")
      end)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj335__congshi.name)
  end
})

-- discarded cards of yours go to your previous or next player
---@param data MoveCardsData[]
local function congshiCards(player, data)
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

tj335__congshi:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj335__congshi.name) and #congshiCards(player, data) > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = congshiCards(player, data)
    local targets = {}
    table.insertIfNeed(targets, player:getLastAlive())
    table.insertIfNeed(targets, player:getNextAlive())
    table.removeOne(targets, player)
    if #targets == 0 or #cards == 0 then return end
    local to = targets[1]
    if #targets > 1 then
      to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj335__congshi-choose",
        skill_name = tj335__congshi.name,
        cancelable = false,
      })[1] or targets[1]
    end
    room:obtainCard(to, cards, true, fk.ReasonGive, player, tj335__congshi.name)
  end,
})

-- 被弃置的牌交给上下家中的友方（都不是友方时给手牌多的那个，少帮缺牌的敌人）
tj335__congshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = table.simpleClone(ai:getEnabledTargets())
    table.sort(targets, function(a, b) return a:getHandcardNum() > b:getHandcardNum() end)
    return { table.find(targets, function(p) return ai:isFriend(p) end) or targets[1] }, 1
  end,
})

return tj335__congshi
