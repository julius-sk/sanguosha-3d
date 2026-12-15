-- General: 谋荀攸 (tj023__mouxunyou) / Skill: 帷謨
-- 原创实现。判断：X 为除你以外手牌数与你相等的角色数；X 为 0 时不能发动。
local weimo = fk.CreateSkill {
  name = "tj023__weimo",
}

Fk:loadTranslationTable{
  ["tj023__weimo"] = "帷謨",
  [":tj023__weimo"] = "其他角色摸牌阶段或弃牌阶段结束时，若其手牌数与你相等，你可以摸一张牌或弃置其一张牌。你的摸牌阶段或弃牌阶段结束时，你可以摸X张牌（X为与你手牌数相等的角色数)。",

  ["tj023__weimo_draw"] = "摸一张牌",
  ["tj023__weimo_discard"] = "弃置 %dest 一张牌",
  ["#tj023__weimo-self"] = "帷謨：你可以摸 %arg 张牌",
}

local function same(player)
  return #table.filter(player.room:getOtherPlayers(player, false), function(p)
    return p:getHandcardNum() == player:getHandcardNum()
  end)
end

weimo:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(weimo.name) or (target.phase ~= Player.Draw and target.phase ~= Player.Discard) then
      return false
    end
    if target == player then return same(player) > 0 end
    return not target.dead and target:getHandcardNum() == player:getHandcardNum()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      return room:askToSkillInvoke(player, { skill_name = weimo.name, prompt = "#tj023__weimo-self:::" .. same(player) })
    end
    local choices = { "tj023__weimo_draw" }
    if not target:isNude() then table.insert(choices, "tj023__weimo_discard::" .. target.id) end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, { choices = choices, skill_name = weimo.name })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      player:drawCards(same(player), weimo.name)
      return
    end
    if event:getCostData(self).choice == "tj023__weimo_draw" then
      player:drawCards(1, weimo.name)
    elseif not target:isNude() then
      local id = room:askToChooseCard(player, { target = target, flag = "he", skill_name = weimo.name })
      room:throwCard(id, weimo.name, target, player)
    end
  end,
})

-- AI：自己回合总摸；他人回合对敌人弃其一张牌（无牌可弃就摸），对友方摸一张。
weimo:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

weimo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj023__weimo_discard") then
        local to = ai.room:getPlayerById(tonumber(c:split(":")[3]))
        if to and ai:isEnemy(to) then return { c }, 1 end
      end
    end
    return { "tj023__weimo_draw" }, 1
  end,
})

return weimo
