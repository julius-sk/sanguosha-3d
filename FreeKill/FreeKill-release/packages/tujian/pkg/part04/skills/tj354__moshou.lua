-- General: 袁胤 (tj354__yuanyin)
-- Skill: 墨守 (tj354__moshou)
-- adapted from tenyear/pkg/tenyear_huicui/skills/moshou.lua

local moshou = fk.CreateSkill{
  name = "tj354__moshou",
}

Fk:loadTranslationTable{
  ["tj354__moshou"] = "墨守",
  [":tj354__moshou"] = "当你成为黑色牌的目标后，你可以摸体力上限张牌，然后若此次摸牌数：大于1，你下次以此法摸牌数-1；为1，你将摸牌数重置为体力上限。",

  ["#tj354__moshou-invoke"] = "墨守：你可以摸%arg张牌",
}

moshou:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moshou.name) and data.card.color == Card.Black
  end,
  on_cost = function(self, event, target, player, data)
    local n = player:getMark(moshou.name)
    if n == 0 then n = player.maxHp end
    return player.room:askToSkillInvoke(player, {
      skill_name = moshou.name,
      prompt = "#tj354__moshou-invoke:::"..n,
    })
  end,
  on_use = function(self, event, target, player, data)
    -- the mark stores the number to draw next time; 0 means "max hp"
    local n = player:getMark(moshou.name)
    if n == 0 then n = player.maxHp end
    player.room:setPlayerMark(player, moshou.name, n > 1 and n - 1 or 0)
    player:drawCards(n, moshou.name)
  end,
})

moshou:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, moshou.name, 0)
end)

-- AI：纯摸牌，总是发动
moshou:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return moshou
