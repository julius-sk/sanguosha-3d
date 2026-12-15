-- General: 界李儒 (tj301__jieliru) / Skill: 灭计 (tj301__mieji)
-- adapted from ol/pkg/ol_exyj/skills/mieji.lua (FreeKill community package, GPL-3.0)
local mieji = fk.CreateSkill{
  name = "tj301__mieji",
}

Fk:loadTranslationTable{
  ["tj301__mieji"] = "灭计",
  [":tj301__mieji"] = "每回合每种颜色各限一次，当你使用的锦囊牌结算完毕进入弃牌堆时，你可以将其置于牌堆顶并选择一名有手牌的其他角色，然后令其选择一项：1.弃置一张锦囊牌；2.依次弃置两张牌。",

  ["#tj301__mieji"] = "灭计：你可以将%arg置于牌堆顶，令一名有手牌的其他角色弃一张锦囊牌或依次弃置两张牌",
  ["#tj301__mieji-discard1"] = "灭计：请弃置一张锦囊牌，或依次弃置两张牌",
  ["#tj301__mieji-discard2"] = "灭计：请再弃置一张牌",

}

mieji:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(mieji.name) and data.card.type == Card.TypeTrick and
      not table.contains(player:getTableMark("tj301__mieji-turn"), data.card:getColorString()) then
      local ids = Card:getIdList(data.card)
      return #ids > 0 and table.every(ids, function(id)
        return player.room:getCardArea(id) == Card.Processing
      end) and table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end),
      min_num = 1,
      max_num = 1,
      prompt = "#tj301__mieji:::" .. data.card:toLogString(),
      skill_name = mieji.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local target = event:getCostData(self).tos[1]
    room:addTableMark(player, "tj301__mieji-turn", data.card:getColorString())
    room:moveCards({
      ids = Card:getIdList(data.card),
      toArea = Card.DrawPile,
      moveReason = fk.ReasonPut,
      skillName = mieji.name,
      proposer = player,
      moveVisible = true,
      drawPilePosition = 1,
    })
    if target.dead or target:isNude() then return end
    local ids = room:askToDiscard(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = mieji.name,
      cancelable = false,
      prompt = "#tj301__mieji-discard1",
    })
    if #ids > 0 and Fk:getCardById(ids[1]).type ~= Card.TypeTrick and not target.dead then
      room:askToDiscard(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = mieji.name,
        cancelable = false,
        prompt = "#tj301__mieji-discard2",
      })
    end
  end,
})

-- AI (batch3): make the enemy with the most hand cards discard.
mieji:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p:getHandcardNum() > n then best, n = p, p:getHandcardNum() end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return mieji