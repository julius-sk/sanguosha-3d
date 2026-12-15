-- General: 杨彪 (tj333__yangbiao) / Skill: 尽节 (tj333__jinjie)
-- 图鉴原创（官方「尽节」只有濒死时的效果，且内容不同）
local jinjie = fk.CreateSkill {
  name = "tj333__jinjie",
}

Fk:loadTranslationTable{
  ["tj333__jinjie"] = "尽节",
  [":tj333__jinjie"] = "当你受到1点伤害后，你可以选择一项：1.移动场上的一张牌；2.从牌堆或弃牌堆中获得一张你指定类型的牌。若如此做，你摸一张牌。当一名角色进入濒死状态时，你可以弃置X张牌并令其回复一点体力（X为此技能本轮发动次数）。",

  ["#tj333__jinjie-choice"] = "尽节：你可以选择一项，然后摸一张牌",
  ["tj333__jinjie_move"] = "移动场上的一张牌",
  ["#tj333__jinjie-move"] = "尽节：移动场上的一张牌",
  ["#tj333__jinjie-save"] = "尽节：你可以弃置%arg张牌，令 %dest 回复1点体力",
  ["@tj333__jinjie-round"] = "尽节",
}

jinjie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinjie.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "basic", "trick", "equip", "Cancel" }
    if #room:canMoveCardInBoard() > 0 then table.insert(choices, 1, "tj333__jinjie_move") end
    local choice = room:askToChoice(player, {
      choices = choices, skill_name = jinjie.name, prompt = "#tj333__jinjie-choice",
    })
    if choice == "Cancel" then return end
    if choice == "tj333__jinjie_move" then
      local tos = room:askToChooseToMoveCardInBoard(player, {
        skill_name = jinjie.name, prompt = "#tj333__jinjie-move", cancelable = true,
      })
      if #tos ~= 2 then return end
      event:setCostData(self, { choice = choice, tos = tos })
    else
      event:setCostData(self, { choice = choice })
    end
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj333__jinjie-round", 1)
    local cost = event:getCostData(self)
    if cost.choice == "tj333__jinjie_move" then
      room:askToMoveCardInBoard(player, { target_one = cost.tos[1], target_two = cost.tos[2], skill_name = jinjie.name })
    else
      local ids = room:getCardsFromPileByRule(".|.|.|.|.|" .. cost.choice, 1, "allPiles")
      if #ids > 0 then
        room:obtainCard(player, ids, true, fk.ReasonJustMove, player, jinjie.name)
      end
    end
    if not player.dead then
      player:drawCards(1, jinjie.name)
    end
  end,
})

-- X 为本轮发动次数（含本次，所以至少 1）
jinjie:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jinjie.name) and target.dying and not target.dead and
      #table.filter(player:getCardIds("he"), function(id) return not player:prohibitDiscard(id) end) >
        player:getMark("@tj333__jinjie-round")
  end,
  on_cost = function(self, event, target, player, data)
    local x = player:getMark("@tj333__jinjie-round") + 1
    local cards = player.room:askToDiscard(player, {
      min_num = x, max_num = x, include_equip = true,
      skill_name = jinjie.name, prompt = "#tj333__jinjie-save::" .. target.id .. ":" .. x,
      cancelable = true, skip = true,
    })
    if #cards == x then
      event:setCostData(self, { cards = cards, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj333__jinjie-round", 1)
    room:throwCard(event:getCostData(self).cards, jinjie.name, player, player)
    if not target.dead and target:isWounded() then
      room:recover{ who = target, num = 1, recoverBy = player, skillName = jinjie.name }
    end
  end,
})

-- 受伤后：体力≤2 拿基本牌（找桃/闪），否则拿锦囊。不选“移动场上的牌”（移动目标没有可用的 AI，会乱移）
jinjie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if ai.player.hp <= 2 then return { "basic" }, 1 end
    return { "trick" }, 1
  end,
})
-- 濒死救人：只救友方，且最多弃两张；不弃桃（桃会直接用来救）
jinjie:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]))
    if not (to and ai:isFriend(to)) or data.min_num > 2 then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards < data.min_num then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 1
  end,
})

return jinjie
