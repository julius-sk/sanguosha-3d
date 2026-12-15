
local chongzhen = fk.CreateSkill {
  name = "ty__chongzhen",
}

Fk:loadTranslationTable{
  ["ty__chongzhen"] = "冲阵",
  [":ty__chongzhen"] = "每当你发动〖龙胆〗使用或打出一张手牌时，你可以立即获得对方的一张手牌或对对方造成1点伤害。"..
  "若其因此失去最后一张手牌或进入濒死状态，你摸两张牌。",

  ["#ty__chongzhen-invoke"] = "冲阵：你可以获得 %dest 的一张手牌或对其造成1点伤害",
  ["ty__chongzhen_hand"] = "获得一张手牌",

  ["$ty__chongzhen1"] = "八面威风杀气飘，勤王保驾显功劳。",
  ["$ty__chongzhen2"] = "臣定保幼主周全。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choices = { "damage1" }
    if not to:isKongcheng() then
      table.insert(choices, 1, "ty__chongzhen_hand")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = chongzhen.name,
      prompt = "#ty__chongzhen-invoke::"..to.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { to }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "ty__chongzhen_hand" then
      local yes = to:getHandcardNum() == 1
      local card = room:askToChooseCard(player, {
        target = to,
        flag = "h",
        skill_name = chongzhen.name,
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, chongzhen.name)
      if yes and not player.dead then
        player:drawCards(2, chongzhen.name)
      end
    else
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = chongzhen.name,
      }
    end
  end,
}

chongzhen:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(chongzhen.name) and
      table.find(data.card.skillNames, function(name)
        return string.find(name, "longdan") ~= nil
      end) then
      local to
      if #data.tos > 0 then
        to = data.tos[1]
      elseif data.card.name == "jink" then
        if data.responseToEvent then
          to = data.responseToEvent.from  -- jink
        end
      end
      if to and not to.dead then
        event:setCostData(self, { tos = { to } })
        return true
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

chongzhen:addEffect(fk.CardResponding, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(chongzhen.name) and
      table.find(data.card.skillNames, function(name)
        return string.find(name, "longdan") ~= nil
      end) then
      local to
      if data.responseToEvent then
        if data.responseToEvent.from == player then
          to = data.responseToEvent.to  -- duel used by zhaoyun
        else
          to = data.responseToEvent.from  -- savage_assault, archery_attack, passive duel
          -- TODO: Lenovo shu zhaoyun may chongzhen liubei when responding to jijiang
        end
        if to and not to.dead then
          event:setCostData(self, { tos = { to } })
          return true
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

chongzhen:addEffect(fk.EnterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.damage and data.damage.skillName == chongzhen.name and not player.dead then
      local skill_event = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect)
      if skill_event and skill_event.data.skill:getSkeleton().name == chongzhen.name and skill_event.data.who == player then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, chongzhen.name)
  end,
})

return chongzhen
