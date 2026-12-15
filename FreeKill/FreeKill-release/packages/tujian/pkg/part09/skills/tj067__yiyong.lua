-- General: 庞会 (tj067__panghui) / Skill: 异勇
-- adapted from tenyear/pkg/tenyear_huicui/skills/yiyong.lua
local yiyong = fk.CreateSkill {
  name = "tj067__yiyong",
}

Fk:loadTranslationTable{
  ["tj067__yiyong"] = "异勇",
  [":tj067__yiyong"] = "当你对其他角色造成伤害时，你可以和受伤角色同时弃置任意张牌（至少为1）。若你弃置的牌点数之和较小或与其相等，你摸X张牌（X为该角色的弃牌数+1）；若你弃置的牌点数之和较大或与其相等，此伤害+1。",

  ["#tj067__yiyong-invoke"] = "异勇：与 %dest 同时弃置任意张牌，根据弃牌点数之和执行效果",
  ["#tj067__yiyong-discard"] = "异勇：弃置至少一张牌，根据弃牌点数之和执行效果",

}

yiyong:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yiyong.name) and
      data.to ~= player and not player:isNude() and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      if room:askToSkillInvoke(player, {
        skill_name = yiyong.name,
        prompt = "#tj067__yiyong-invoke::"..data.to.id,
      }) then
        event:setCostData(self, {tos = {data.to}})
        return true
      end
    else
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = yiyong.name,
        pattern = "false",
        prompt = "#tj067__yiyong-invoke::"..data.to.id,
        cancelable = true,
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local result = room:askToJointCards(player, {
      players = {player, data.to},
      min_num = 1,
      max_num = 999,
      include_equip = true,
      cancelable = false,
      skill_name = yiyong.name,
      prompt = "#tj067__yiyong-discard",
      will_throw = true,
    })
    local n1, n2 = 0, 0
    for _, id in ipairs(result[player]) do
      n1 = n1 + Fk:getCardById(id).number
    end
    for _, id in ipairs(result[data.to]) do
      n2 = n2 + Fk:getCardById(id).number
    end
    local moves = {}
    table.insert(moves, {
      from = player,
      ids = result[player],
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonDiscard,
      proposer = player,
    })
    if #result[data.to] > 0 then
      table.insert(moves, {
        from = data.to,
        ids = result[data.to],
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = data.to,
      })
    end
    room:moveCards(table.unpack(moves))
    if n1 <= n2 and not player.dead then
      player:drawCards(1 + #result[data.to], yiyong.name)
    end
    if n1 >= n2 then
      data:changeDamage(1)
    end
  end,
})

-- AI：只对敌人发动。同时弃牌时双方都只弃一张：从最不值钱的几张里挑点数最大的
-- （发动者想点数大于等于对方使伤害+1；受伤者想点数更大来挡掉加伤）
yiyong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})
yiyong:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local cheap = table.slice(cards, 1, 4)
    table.sort(cheap, function(a, b) return Fk:getCardById(a).number > Fk:getCardById(b).number end)
    return { cheap[1] }, 1
  end,
})

return yiyong
