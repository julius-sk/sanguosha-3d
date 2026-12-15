-- General: tj142__zhangxingcai (张星彩)  Skill: 甚贤
-- adapted from ol/pkg/xinghe/skills/shenxian.lua

local shenxian = fk.CreateSkill {
  name = "tj142__shenxian",
}

Fk:loadTranslationTable{
  ["tj142__shenxian"] = "甚贤",
  [":tj142__shenxian"] = "每当其他角色于你的回合外非因使用而失去基本牌后，你可以摸一张牌且可以选择交给一名其他角色。",

  ["#tj142__shenxian-give"] = "甚贤：你可以将摸到的牌交给一名其他角色",
}

shenxian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shenxian.name) and player.room.current ~= player then
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.moveReason ~= fk.ReasonUse then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              info.beforeCard.type == Card.TypeBasic then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = player:drawCards(1, shenxian.name)
    if player.dead or #ids == 0 or not table.contains(player:getCardIds("h"), ids[1]) then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    local to = room:askToChoosePlayers(player, {
      skill_name = shenxian.name,
      min_num = 1,
      max_num = 1,
      targets = others,
      prompt = "#tj142__shenxian-give",
      cancelable = true,
    })
    if #to > 0 then
      room:moveCardTo(ids, Card.PlayerHand, to[1], fk.ReasonGive, shenxian.name, nil, false, player)
    end
  end,
})

-- AI：摸牌总是发动；自己手牌超出上限时，把摸到的牌交给手牌最少（且比自己少）的队友。
shenxian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
shenxian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local me = ai.player
    if me:getHandcardNum() <= me:getMaxCards() then return {}, 0 end
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and p:getHandcardNum() < me:getHandcardNum() - 1 and
        (not to or p:getHandcardNum() < to:getHandcardNum()) then
        to = p
      end
    end
    return to and { to } or {}, 1
  end,
})

return shenxian
