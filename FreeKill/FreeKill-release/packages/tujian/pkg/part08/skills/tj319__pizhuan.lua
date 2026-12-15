-- General: 蔡邕 (tj319__caiyong) / Skill: 辟撰 (tj319__pizhuan)
-- 图鉴版改动很大，基本重写；“书”的写法参考 yj/pkg/yj2017/skills/pizhuan.lua (FreeKill community package, GPL-3.0)
local pizhuan = fk.CreateSkill {
  name = "tj319__pizhuan",
  derived_piles = "$tj319__book",
}

Fk:loadTranslationTable{
  ["tj319__pizhuan"] = "辟撰",
  [":tj319__pizhuan"] = "每名角色的回合开始时，你可以秘密选择一个颜色，当你使用此颜色的牌指定目标后，或当你成为其他角色使用此颜色的牌的目标后，你可以将牌堆顶的一张牌扣置于你的武将牌上，称为“书”；你的手牌上限增加“书”数。每轮开始时，你获得四张“书”。（你最多拥有游戏角色张“书”）",

  ["$tj319__book"] = "书",
  ["#tj319__pizhuan-color"] = "辟撰：你可以秘密选择一个颜色，本回合使用或被其他角色使用此颜色的牌时可以获得“书”",
  ["#tj319__pizhuan-invoke"] = "辟撰：你可以将牌堆顶的一张牌扣置为“书”",
}

local function room_limit(player)
  return #Fk:currentRoom().players
end

local function space(player)
  return room_limit(player) - #player:getPile("$tj319__book")
end

pizhuan:addEffect(fk.TurnStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(pizhuan.name)
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "red", "black", "Cancel" },
      skill_name = pizhuan.name,
      prompt = "#tj319__pizhuan-color",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    -- 没有 @ 前缀的标记不会显示给任何人（秘密选择）
    player.room:setPlayerMark(player, "tj319__pizhuan_color-turn", event:getCostData(self).choice)
  end,
})

local spec = {
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = pizhuan.name, prompt = "#tj319__pizhuan-invoke" })
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("$tj319__book", player.room:getNCards(1), false, pizhuan.name)
  end,
}

pizhuan:addEffect(fk.TargetSpecified, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pizhuan.name) and data.firstTarget and
      player:getMark("tj319__pizhuan_color-turn") ~= 0 and
      data.card:getColorString() == player:getMark("tj319__pizhuan_color-turn") and space(player) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

pizhuan:addEffect(fk.TargetConfirmed, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pizhuan.name) and data.from ~= player and
      player:getMark("tj319__pizhuan_color-turn") ~= 0 and
      data.card:getColorString() == player:getMark("tj319__pizhuan_color-turn") and space(player) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- 每轮开始时获得四张“书”（不超过上限）
pizhuan:addEffect(fk.RoundStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(pizhuan.name) and space(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = math.min(4, space(player))
    player:addToPile("$tj319__book", player.room:getNCards(n), false, pizhuan.name)
  end,
})

pizhuan:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(pizhuan.name) then
      return #player:getPile("$tj319__book")
    end
  end,
})

-- AI：秘密选手牌里较多的颜色；置“书”没有代价，总是发动
pizhuan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local red, black = 0, 0
    for _, id in ipairs(ai.player:getCardIds("h")) do
      local c = Fk:getCardById(id).color
      if c == Card.Red then red = red + 1 elseif c == Card.Black then black = black + 1 end
    end
    return { red > black and "red" or "black" }, 1
  end,
})
pizhuan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return pizhuan
