-- General: 徐氏 (tj242__xushi)
-- Skill: 问卦 (tj242__wengua)
-- adapted from yj/pkg/yj2017/skills/wengua.lua (GPL-3.0)
local wengua = fk.CreateSkill {
  name = "tj242__wengua",
  attached_skill_name = "tj242__wengua&",
}

Fk:loadTranslationTable{
  ["tj242__wengua"] = "问卦",
  [":tj242__wengua"] = "每名角色出牌阶段限一次，其可以交给你一张牌并展示（若为你则改为展示一张牌），若此牌是黑色锦囊牌，你加一点体力上限（最大为5）并回复1点体力，然后你可以将此牌置于牌堆顶或牌堆底，你与其从另一端各摸一张牌。",

  ["#tj242__wengua"] = "问卦：展示一张牌，若为黑色锦囊牌你加体力上限并回复体力，然后可将之置于牌堆顶或牌堆底并从另一端摸牌",
  ["#tj242__wengua-choice"] = "问卦：你可以将 %arg 置于牌堆顶或牌堆底，然后你与 %dest 从另一端各摸一张牌",
}

--- shared resolution, also called by the attached skill "tj242__wengua&"
---@param room Room
---@param owner ServerPlayer @ the skill owner (already holds the card)
---@param giver ServerPlayer @ the character who started the effect (may be owner)
---@param id integer
wengua.doWengua = function(room, owner, giver, id)
  local name = "tj242__wengua"
  if owner.dead or not table.contains(owner:getCardIds("he"), id) then return end
  owner:showCards({id})
  if owner.dead then return end
  local card = Fk:getCardById(id)
  if card.color == Card.Black and card.type == Card.TypeTrick then
    if owner.maxHp < 5 then
      room:changeMaxHp(owner, 1)
    end
    if not owner.dead and owner:isWounded() then
      room:recover{
        who = owner,
        num = 1,
        recoverBy = owner,
        skillName = name,
      }
    end
    if owner.dead then return end
  end
  if not table.contains(owner:getCardIds("he"), id) then return end
  local choice = room:askToChoice(owner, {
    choices = {"Top", "Bottom", "Cancel"},
    skill_name = name,
    prompt = "#tj242__wengua-choice::"..giver.id..":"..card:toLogString(),
  })
  if choice == "Cancel" then return end
  room:moveCards({
    ids = {id},
    from = owner,
    toArea = Card.DrawPile,
    moveReason = fk.ReasonPut,
    skillName = name,
    drawPilePosition = choice == "Bottom" and -1 or 1,
    moveVisible = true,
  })
  local fromPlace = choice == "Top" and "bottom" or "top"
  if not owner.dead then
    owner:drawCards(1, name, fromPlace)
  end
  if giver ~= owner and not giver.dead then
    giver:drawCards(1, name, fromPlace)
  end
end

wengua:addEffect("active", {
  anim_type = "support",
  prompt = "#tj242__wengua",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(wengua.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    wengua.doWengua(room, effect.from, effect.from, effect.cards[1])
  end,
})

-- AI：有黑色锦囊且能加上限/回血时展示它；否则展示最不值钱的牌，放到牌堆底换一张新牌。
-- 置于牌堆顶/底的询问：使用者是敌人就取消（不让其摸牌），否则放牌堆底。
wengua:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    if player.maxHp < 5 or player:isWounded() then
      local bt = table.find(cards, function(id)
        local c = Fk:getCardById(id)
        return c.color == Card.Black and c.type == Card.TypeTrick
      end)
      if bt then return { { bt }, {} }, 200 end
    end
    ai:sortCards(cards, "keep_value")
    if Fk:getCardById(cards[1]).trueName == "peach" then return end
    return { { cards[1] }, {} }, 10
  end,
})
wengua:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local giver = ai.room:getPlayerById(tonumber(ai.data[6]:split(":")[3]))
    if giver and ai:isEnemy(giver) then return { "Cancel" }, 0 end
    return { "Bottom" }, 1
  end,
})

return wengua
