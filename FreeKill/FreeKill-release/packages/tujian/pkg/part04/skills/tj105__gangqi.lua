-- General: tj105__moumachao (谋马超)  Skill: 钢骑
-- 第一句（令非锁定技失效）参照界马超〖铁骑〗的做法（freekill-core 的 UncompulsoryInvalidity 标记, GPL-3.0）；其余原创。

local gangqi = fk.CreateSkill {
  name = "tj105__gangqi",
}

Fk:loadTranslationTable{
  ["tj105__gangqi"] = "钢骑",
  [":tj105__gangqi"] = "当你使用【杀】指定目标后，你可以令其本回合非锁定技失效，然后你可以声明一种颜色并令【杀】的目标弃置任意张牌，"..
  "然后你展示目标一张牌，若此牌颜色与你声明的相同，则此【杀】不计入次数限制、不可被响应且伤害+1；与你声明颜色不同，你摸一张牌。",

  ["#tj105__gangqi-invoke"] = "钢骑：是否令 %dest 本回合非锁定技失效？",
  ["#tj105__gangqi-color"] = "钢骑：你可以声明一种颜色，然后 %dest 弃置任意张牌，你再展示其一张牌",
  ["#tj105__gangqi-discard"] = "钢骑：%src 声明了%arg，你可以弃置任意张牌（之后其展示你的一张牌，颜色相同则此【杀】不可响应且伤害+1）",
  ["#tj105__gangqi-show"] = "钢骑：展示 %dest 的一张牌",
}

gangqi:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gangqi.name) and data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = gangqi.name,
      prompt = "#tj105__gangqi-invoke::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    room:addPlayerMark(to, MarkEnum.UncompulsoryInvalidity .. "-turn")
    if player.dead or to.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "red", "black", "Cancel" },
      skill_name = gangqi.name,
      prompt = "#tj105__gangqi-color::" .. to.id,
    })
    if choice == "Cancel" then return end
    room:sendLog{ type = "#Choice", from = player.id, arg = choice, toast = true }
    if not to:isNude() then
      room:askToDiscard(to, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        skill_name = gangqi.name,
        cancelable = true,
        prompt = "#tj105__gangqi-discard:" .. player.id .. "::" .. choice,
      })
    end
    if player.dead or to.dead or to:isNude() then return end
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = gangqi.name,
      prompt = "#tj105__gangqi-show::" .. to.id,
    })
    to:showCards({ id })
    local color = Fk:getCardById(id):getColorString()
    if color == choice then
      if not data.use.extraUse then
        player:addCardUseHistory(data.card.trueName, -1)
        data.use.extraUse = true
      end
      data.use.disresponsiveList = table.simpleClone(room.players)
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif color == "red" or color == "black" then
      player:drawCards(1, gangqi.name)
    end
  end,
})

-- AI：只对敌人发动；总是声明颜色（相同则强化此杀，不同则摸牌），按其装备区多数颜色猜，默认黑色
gangqi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})
gangqi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local parts = (ai.data[6] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    local red, black = 0, 0
    for _, id in ipairs(to and to:getCardIds("e") or {}) do
      if Fk:getCardById(id).color == Card.Red then red = red + 1 else black = black + 1 end
    end
    return { red > black and "red" or "black" }, 1
  end,
})

return gangqi
