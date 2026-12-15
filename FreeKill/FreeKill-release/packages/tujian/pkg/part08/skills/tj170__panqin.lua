-- General: 谋孟获 (tj170__moumenghuo) / Skill: 叛侵 (tj170__panqin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/panqin.lua (FreeKill community package, GPL-3.0)
local panqin = fk.CreateSkill{
  name = "tj170__panqin",
}

Fk:loadTranslationTable{
  ["tj170__panqin"] = "叛侵",
  [":tj170__panqin"] = "①每名角色的出牌阶段结束时或弃牌阶段结束时，你可以将弃牌堆中你本阶段弃置的牌当【南蛮入侵】使用。当此牌指定目标后，若目标数不小于转化此牌的牌数，你执行并移除“蛮王”的最后一项，然后加1点体力上限并回复1点体力。②当你于回合外受到伤害后，你可以失去此技能然后将手牌补至体力上限并进入调离状态直到该回合结束。",

  ["#tj170__panqin-invoke"] = "叛侵：你可以将弃牌堆中你弃置的牌当【南蛮入侵】使用",

  ["#tj170__panqin-leave"] = "叛侵：你可以失去此技能，将手牌补至体力上限并进入调离状态直到本回合结束",
  ["#tj170__panqin_delete-invoke"] = "叛侵：你可以将弃牌堆中你弃置的牌当【南蛮入侵】使用，执行并移除“蛮王”的最后一项，加1点体力上限并回复1点体力",

}

local function doManwang(player, i)
  local room = player.room
  if i == 1 then
    room:handleAddLoseSkills(player, "tj170__panqin")
  elseif i == 2 then
    player:drawCards(1, "tj170__manwang")
  elseif i == 3 then
    room:changeShield(player, 1)
  elseif i == 4 then
    player:drawCards(2, "tj170__manwang")
    room:handleAddLoseSkills(player, "-tj170__panqin")
  end
end

panqin:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    -- 牌面：每名角色的出牌阶段结束时或弃牌阶段结束时
    if player:hasSkill(panqin.name) and (target.phase == Player.Play or target.phase == Player.Discard) then
      local ids = {}
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerHand) and
                table.contains(player.room.discard_pile, info.cardId) then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      end, Player.HistoryPhase)
      if #ids == 0 then return end
      local card = Fk:cloneCard("savage_assault")
      card:addSubcards(ids)
      local tos = table.filter(player.room:getOtherPlayers(player, false), function(p)
        return not player:isProhibited(p, card)
      end)
      if not player:prohibitUse(card) and #tos > 0 then
        event:setCostData(self, {cards = ids, tos = tos})
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards_num = #event:getCostData(self).cards
    local tos_num = #event:getCostData(self).tos
    return room:askToSkillInvoke(player, {
      skill_name = panqin.name,
      prompt = (player:getMark("tj170__manwang") < 4 and tos_num >= cards_num) and "#tj170__panqin_delete-invoke" or "#tj170__panqin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    local tos = event:getCostData(self).tos
    room:useVirtualCard("savage_assault", cards, player, tos, panqin.name)
    if #tos >= #cards and not player.dead then
      doManwang(player, 4 - player:getMark("tj170__manwang"))
      if player:getMark("tj170__manwang") < 4 and not player.dead then
        room:addPlayerMark(player, "tj170__manwang")
        room:changeMaxHp(player, 1)
        if player:isWounded() and not player.dead then
          room:recover{
            who = player,
            num = 1,
            recoverBy = player,
            skillName = panqin.name,
          }
        end
      end
    end
  end,
})

-- ② 回合外受到伤害后：可失去此技能，将手牌补至体力上限并进入调离（移出游戏）状态直到该回合结束
panqin:addEffect(fk.Damaged, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(panqin.name) and player.room.current ~= player
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = panqin.name, prompt = "#tj170__panqin-leave" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-tj170__panqin")
    if player.dead then return end
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then player:drawCards(n, panqin.name) end
    if player.dead then return end
    -- 调离的公共做法见 pkg/cards/skills/tj__lure_tiger.lua
    room:setPlayerMark(player, "@@tj_lure_tiger-turn", 1)
    room:setPlayerMark(player, MarkEnum.PlayerRemoved .. "-turn", 1)
  end,
})

-- AI：【南蛮入侵】的目标里敌人不少于队友才用（能移除蛮王一项时放宽一名）；回合外受伤后只在体力 1 或能补 3 张以上时离场
panqin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local p = ai.player
    if prompt:startsWith("#tj170__panqin-leave") then
      return p.hp <= 1 or p.maxHp - p:getHandcardNum() >= 3
    end
    local e, f = 0, 0
    for _, q in ipairs(ai.room:getOtherPlayers(p, false)) do
      if ai:isEnemy(q) then e = e + 1 else f = f + 1 end
    end
    if prompt:startsWith("#tj170__panqin_delete") then return e >= f - 1 end
    return e > f
  end,
})

return panqin
