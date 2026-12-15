-- General: 周妃 (tj246__zhoufei) / Skill: 良缘 (tj246__liangyuan)
-- original。读法（见 status.json notes）：
-- * “箜”是周妃武将牌上的牌（私有牌堆 tj246__kong，明置）。
-- * 准备阶段（任意角色的）：你可以将当前回合角色任意张牌（手牌或装备区）置于其武将牌上；
--   当你回复或失去体力后：你可以将当前回合角色 X 张牌置于其武将牌上（X 为“箜”数，其牌不足时全放）。
--   置于其武将牌上的牌放在其私有牌堆 tj246__liangyuan。
-- * 若如此做，该角色本回合的结束阶段：你可以使用一张任意角色武将牌上的牌（任何私有牌堆），
--   然后该角色获得其武将牌上剩余的〖良缘〗牌。
local liangyuan = fk.CreateSkill{
  name = "tj246__liangyuan",
}

Fk:loadTranslationTable{
  ["tj246__liangyuan"] = "良缘",
  [":tj246__liangyuan"] = "你武将牌上的牌称为「箜」牌。准备阶段 / 当你回复或失去体力后，你可以将任意 / 与你「箜」牌数等量张当前回合角色的牌置于其武将牌上。若如此做，其结束阶段，你可以使用一张置于任意武将牌上的牌，其获得任意其余牌。",

  ["tj246__kong"] = "箜",
  ["tj246__liangyuan_pile"] = "良缘",
  ["#tj246__liangyuan-start"] = "良缘：你可以将 %dest 任意张牌置于其武将牌上",
  ["#tj246__liangyuan-hp"] = "良缘：你可以将 %dest 的 %arg 张牌置于其武将牌上",
  ["#tj246__liangyuan-take"] = "良缘：获得任意张你武将牌上的“良缘”牌",
  ["#tj246__liangyuan-use"] = "良缘：你可以使用一张武将牌上的牌",
  ["@@tj246__liangyuan-turn"] = "良缘",
}

local PILE = "tj246__liangyuan_pile"

local function put(player, to, ids)
  local room = player.room
  to:addToPile(PILE, ids, true, liangyuan.name, player)
  if not to.dead then
    room:addTableMarkIfNeed(to, "@@tj246__liangyuan-turn", player.id)
  end
end

liangyuan:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(liangyuan.name) and target.phase == Player.Start and target == player.room.current and
      not target.dead and not target:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = #target:getCardIds("he")
    local ids = room:askToChooseCards(player, {
      target = target,
      min = 1,
      max = n,
      flag = "he",
      skill_name = liangyuan.name,
      prompt = "#tj246__liangyuan-start::" .. target.id,
      cancelable = true,
    })
    if #ids > 0 then
      event:setCostData(self, { tos = { target }, cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    put(player, target, event:getCostData(self).cards)
  end,
})

local hpSpec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    local cur = player.room.current
    return target == player and player:hasSkill(liangyuan.name) and #player:getPile("tj246__kong") > 0 and
      cur and not cur.dead and not cur:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cur = room.current
    local n = math.min(#player:getPile("tj246__kong"), #cur:getCardIds("he"))
    local ids = room:askToChooseCards(player, {
      target = cur,
      min = n,
      max = n,
      flag = "he",
      skill_name = liangyuan.name,
      prompt = "#tj246__liangyuan-hp::" .. cur.id .. ":" .. n,
      cancelable = true,
    })
    if #ids > 0 then
      event:setCostData(self, { tos = { cur }, cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    put(player, event:getCostData(self).tos[1], event:getCostData(self).cards)
  end,
}
liangyuan:addEffect(fk.HpRecover, hpSpec)
liangyuan:addEffect(fk.HpLost, hpSpec)

-- 结束阶段：周妃可以使用一张任意武将牌上的牌，然后该角色从其余的〖良缘〗牌中获得任意张
liangyuan:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Finish and table.contains(target:getTableMark("@@tj246__liangyuan-turn"), player.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(target, "@@tj246__liangyuan-turn", player.id)
    if not player.dead then
      local ids = {}
      for _, p in ipairs(room.alive_players) do
        for _, pile in pairs(p.special_cards) do
          table.insertTable(ids, pile)
        end
      end
      if #ids > 0 then
        room:askToUseRealCard(player, {
          pattern = ids,
          skill_name = liangyuan.name,
          prompt = "#tj246__liangyuan-use",
          expand_pile = ids,
          cancelable = true,
        })
      end
    end
    -- 其获得任意其余牌：由该角色自己挑（用户 2026-12-13 裁定）；没挑的牌留在其武将牌上
    if not target.dead and #target:getPile(PILE) > 0 then
      local rest = target:getPile(PILE)
      local pick = room:askToChooseCards(target, {
        target = target,
        min = 0,
        max = #rest,
        flag = { card_data = { { PILE, rest } } },
        skill_name = liangyuan.name,
        prompt = "#tj246__liangyuan-take",
      })
      if pick and #pick > 0 then
        room:obtainCard(target, pick, true, fk.ReasonPrey, target, liangyuan.name)
      end
    end
  end,
})

-- AI：当前回合角色是敌人时把其牌尽量多地放上去（本回合用不了）；是自己时准备阶段放一张最不值钱的（触发灵箜摸牌，结束阶段拿回）；
-- 友方不放。结束阶段拿回自己的〖良缘〗牌时全拿。
liangyuan:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    local ids = {}
    for _, area in ipairs(ai.data.data) do table.insertTable(ids, area[2]) end
    if (ex.prompt or ""):startsWith("#tj246__liangyuan-take") then
      return table.slice(ids, 1, (ex.max or #ids) + 1), 1
    end
    local to = ai.room:getPlayerById(ex.to)
    if to and ai:isEnemy(to) then
      return table.slice(ids, 1, ex.max + 1), 1
    end
    if to == ai.player and ex.min <= 1 then
      local own = table.filter(ids, function(id) return table.contains(ai.player:getCardIds("he"), id) end)
      if #own == 0 then return {}, 0 end
      ai:sortCards(own, "keep_value")
      return { own[1] }, 1
    end
    return {}, 0
  end,
})

return liangyuan
