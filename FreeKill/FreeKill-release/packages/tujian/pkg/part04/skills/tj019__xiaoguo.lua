-- General: 谋乐进 (tj019__moulejin)
-- Skill: 骁果 (tj019__xiaoguo)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiaoguo.lua

local xiaoguo = fk.CreateSkill{
  name = "tj019__xiaoguo",
}

Fk:loadTranslationTable{
  ["tj019__xiaoguo"] = "骁果",
  [":tj019__xiaoguo"] = "其他角色的结束阶段，你可以重铸一张牌。若如此做，除非该角色弃置一张装备牌，否则受到你造成的一点伤害且你可以随机废除其一个装备栏。如果其弃置的装备牌颜色与你重铸的牌颜色相同，你再摸一张牌。",

  ["#tj019__xiaoguo-invoke"] = "骁果：你可以重铸一张牌，%dest 需弃置一张装备牌，否则你对其造成1点伤害",
  ["#tj019__xiaoguo-discard"] = "骁果：你需弃置一张装备牌，否则 %src 对你造成1点伤害且可以废除你一个装备栏",
  ["#tj019__xiaoguo-abort"] = "骁果：是否随机废除 %dest 的一个装备栏？",
}

xiaoguo:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(xiaoguo.name) and target.phase == Player.Finish and
      not target.dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = xiaoguo.name,
      prompt = "#tj019__xiaoguo-invoke::"..target.id,
      cancelable = true,
    })
    if #card > 0 then
      event:setCostData(self, { tos = { target }, cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local color = Fk:getCardById(id).color
    room:recastCard({ id }, player, xiaoguo.name)
    if target.dead then return end
    local discard = room:askToDiscard(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = xiaoguo.name,
      pattern = ".|.|.|.|.|equip",
      prompt = "#tj019__xiaoguo-discard:"..player.id,
      cancelable = true,
    })
    if #discard > 0 then
      if not player.dead and color ~= Card.NoColor and Fk:getCardById(discard[1]).color == color then
        player:drawCards(1, xiaoguo.name)
      end
    else
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = xiaoguo.name,
      }
      if player.dead or target.dead then return end
      local slots = target:getAvailableEquipSlots()
      if #slots > 0 and room:askToSkillInvoke(player, {
        skill_name = xiaoguo.name,
        prompt = "#tj019__xiaoguo-abort::"..target.id,
      }) then
        room:abortPlayerArea(target, { table.random(slots) })
      end
    end
  end,
})

local function promptTarget(ai)
  local parts = (ai.data[2] or ""):split(":")
  return parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
end

-- AI（乐进）：只对敌人发动；重铸不亏牌，挑最不值钱的一张
xiaoguo:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local to = promptTarget(ai)
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

-- AI（被骁果的角色）：有装备就弃最不值钱的一件，免掉1点伤害和废装备栏
xiaoguo:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

-- AI（乐进）：对敌人总是废除装备栏
xiaoguo:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = promptTarget(ai)
    return to ~= nil and ai:isEnemy(to)
  end,
})

return xiaoguo
