-- General: tj058__mouyanghu (谋羊祜)  Skill: tj058__deshao (德劭)
-- adapted from tenyear/tenyear_huicui/skills/deshao.lua
local deshao = fk.CreateSkill{
  name = "tj058__deshao",
}

Fk:loadTranslationTable{
  ["tj058__deshao"] = "德劭",
  [":tj058__deshao"] = "当你成为其他角色使用牌的目标时，你可以摸一张牌，然后① 若该角色的手牌数大于你，你弃置其一张牌；②若该角色的手牌数小于你，你弃置你们手牌数差数量的牌对其造成一点伤害；③若该角色的手牌数等于你，你获得一点护甲。",

  ["#tj058__deshao-invoke"] = "德劭：你可以摸一张牌，然后根据 %dest 与你的手牌数执行效果",
  ["#tj058__deshao-discard"] = "德劭：请弃置%arg张牌，对 %dest 造成1点伤害",
}

deshao:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(deshao.name) and data.from and data.from ~= player
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = deshao.name,
      prompt = "#tj058__deshao-invoke::" .. data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    player:drawCards(1, deshao.name)
    if player.dead or from.dead then return end
    local x, y = from:getHandcardNum(), player:getHandcardNum()
    if x > y then
      if not from:isNude() then
        local id = room:askToChooseCard(player, {
          target = from,
          flag = "he",
          skill_name = deshao.name,
        })
        room:throwCard(id, deshao.name, from, player)
      end
    elseif x < y then
      local n = y - x
      local cards = room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = deshao.name,
        cancelable = false,
        prompt = "#tj058__deshao-discard::" .. from.id .. ":" .. n,
      })
      if #cards >= n and not from.dead then
        room:damage{
          from = player,
          to = from,
          damage = 1,
          skillName = deshao.name,
        }
      end
    else
      room:changeShield(player, 1)
    end
  end,
})

-- AI (batch3): vs enemies always (discard theirs / shield / damage for <=2 cards); vs friends only when it ends in a shield.
deshao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local from = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    if not from then return true end
    local x, y = from:getHandcardNum(), ai.player:getHandcardNum() + 1
    if ai:isEnemy(from) then return x >= y or y - x <= 2 end
    return x == y
  end,
})

return deshao
