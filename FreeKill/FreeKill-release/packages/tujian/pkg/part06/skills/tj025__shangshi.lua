-- General: tj025__zhangchunhua (张春华)  Skill: tj025__shangshi (伤逝)
-- adapted from yj/yj2011/skills/shangshi.lua
local shangshi = fk.CreateSkill{
  name = "tj025__shangshi",
}

Fk:loadTranslationTable{
  ["tj025__shangshi"] = "伤逝",
  [":tj025__shangshi"] = "当你的手牌数小于X时，你将手牌摸至X张（X为你已损失的体力值且至少为1）；每轮限一次，当你因伤逝摸牌时，你可以弃置任意张手牌；若以此法弃置了所有手牌，你增加一点体力上限。",

  ["#tj025__shangshi-discard"] = "伤逝：你可以弃置任意张手牌（每轮限一次），若弃置了所有手牌，你加1点体力上限",
}

local function getX(player)
  return math.max(player:getLostHp(), 1)
end

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shangshi.name) and player:getHandcardNum() < getX(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("tj025__shangshi-round") == 0 and not player:isKongcheng() then
      local all = #player:getCardIds("h")
      local cards = room:askToDiscard(player, {
        min_num = 1,
        max_num = all,
        include_equip = false,
        skill_name = shangshi.name,
        cancelable = true,
        prompt = "#tj025__shangshi-discard",
        skip = true,
      })
      if #cards > 0 then
        room:setPlayerMark(player, "tj025__shangshi-round", 1)
        local throw_all = #cards == all
        room:throwCard(cards, shangshi.name, player, player)
        if player.dead then return end
        if throw_all then
          room:changeMaxHp(player, 1)
          if player.dead then return end
        end
      end
    end
    local n = getX(player) - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, shangshi.name)
    end
  end,
}

shangshi:addEffect(fk.HpChanged, spec)
shangshi:addEffect(fk.MaxHpChanged, spec)
shangshi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shangshi.name) and player:getHandcardNum() < getX(player) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})
-- hand may already be short when the game starts
shangshi:addEffect(fk.AfterDrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shangshi.name) and player:getHandcardNum() < getX(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

-- 弃光手牌：之后会摸到 X+1 张并加1体力上限，牌数只增不减，所以总是全弃；
-- 只有濒死时手里有桃/酒才不弃（不能冒险扔掉救命牌）
shangshi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if ai.player.hp < 1 and table.find(cards, function(id)
      local name = Fk:getCardById(id).trueName
      return name == "peach" or name == "analeptic"
    end) then
      return {}, 0
    end
    return cards, #cards
  end,
})

return shangshi
