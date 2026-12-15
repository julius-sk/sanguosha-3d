-- General: 张温 (tj377__zhangwen) / Skill: 颂蜀 (tj377__songshu)
-- original（图鉴牌面与各服官方「颂蜀」都不同）
-- 取舍：「每人至多两次」按每次发动分别计（下次发动重新计）；获得的两张牌各自随机，类别只要与使用的牌不同即可；
-- 牌堆里没有符合的牌就少拿或不拿。
local songshu = fk.CreateSkill {
  name = "tj377__songshu",
}

Fk:loadTranslationTable{
  ["tj377__songshu"] = "颂蜀",
  [":tj377__songshu"] = "出牌阶段限一次，你可选择一名其他角色并与其各从牌堆随机获得1张你指定类型的牌，然后直到你的下个回合开始，你与其使用该类型的牌时，从牌堆随机获得2张与使用的牌类型不同的牌（每人至多两次）。",

  ["#tj377__songshu"] = "颂蜀：指定一种类别并选择一名其他角色，你与其各从牌堆随机获得一张该类别的牌",
  ["@tj377__songshu"] = "颂蜀",
}

local TYPE = "@tj377__songshu"       -- 角色标记：指定的类别（basic / trick / equip）
local OWNER = "tj377__songshu_owner" -- 角色标记：发动者 id
local TIMES = "tj377__songshu_times" -- 角色标记：已触发次数

songshu:addEffect("active", {
  anim_type = "support",
  prompt = "#tj377__songshu",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    return UI.ComboBox { choices = { "basic", "trick", "equip" } }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(songshu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local tp = self.interaction.data or "basic"
    for _, p in ipairs({ player, to }) do
      if not p.dead then
        local ids = room:getCardsFromPileByRule(".|.|.|.|.|" .. tp, 1, "drawPile")
        if #ids > 0 then
          room:obtainCard(p, ids, true, fk.ReasonJustMove, p, songshu.name)
        end
      end
    end
    for _, p in ipairs({ player, to }) do
      if not p.dead then
        room:setPlayerMark(p, TYPE, tp)
        room:setPlayerMark(p, OWNER, player.id)
        room:setPlayerMark(p, TIMES, 0)
      end
    end
  end,
})

songshu:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not target.dead and target:getMark(OWNER) == player.id and target:getMark(TIMES) < 2 and
      target:getMark(TYPE) == data.card:getTypeString()
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(target, TIMES, 1)
    local ids = room:getCardsFromPileByRule(".|.|.|.|.|^" .. data.card:getTypeString(), 2, "drawPile")
    if #ids > 0 then
      room:obtainCard(target, ids, true, fk.ReasonJustMove, target, songshu.name)
    end
  end,
})

-- 直到你的下个回合开始
songshu:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.players) do
      if p:getMark(OWNER) == player.id then
        room:setPlayerMark(p, TYPE, 0)
        room:setPlayerMark(p, OWNER, 0)
        room:setPlayerMark(p, TIMES, 0)
      end
    end
  end,
})

-- AI：指定【基本牌】（最常使用，后续最容易触发摸两张），选收益最高的队友；只有敌人可选时不发动。
songshu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    ai.handler:update("Interaction", "1", "update", "basic")
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:drawCards(ai.player, 1, self.skill_name)
          logic:drawCards(p, 1, self.skill_name)
        end)
        if v > best_val then best, best_val = { {}, { p }, "basic" }, v end
      end
    end
    return best, best_val
  end,
})

return songshu
