local yibao = fk.CreateSkill {
  name = "yibao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["yibao"] = "疑暴",
  [":yibao"] = "锁定技，当你造成或受到伤害后，令受伤角色摸三张牌，若你为伤害来源，则随机废除受伤角色的一个装备栏，然后你观看其手牌并获得其中两张。",

  ["#yibao-prey"] = "疑暴：获得 %dest 两张手牌",
}

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yibao.name) and data.to:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = yibao.name
    local room = player.room
    data.to:drawCards(3, skillName)

    if data.from == player and data.to:isAlive() then
      local availableEquipSlots = data.to:getAvailableEquipSlots()
      if #availableEquipSlots > 0 then
        room:abortPlayerArea(data.to, room:tableRandomPick(availableEquipSlots))
      end

      if player:isAlive() and data.to:isAlive() and player ~= data.to and not data.to:isKongcheng() then
        local num = math.min(2, data.to:getHandcardNum())
        local ids = room:askToChooseCards(player, {
          min = num,
          max = num,
          target = data.to,
          flag = { card_data = { { "$Hand", data.to:getCardIds("h") } } },
          skill_name = skillName,
          prompt = "#yibao-prey::" .. data.to.id,
        })

        room:obtainCard(player, ids, false, fk.ReasonPrey, player, skillName)
      end
    end
  end,
}

yibao:addEffect(fk.Damage, spec)
yibao:addEffect(fk.Damaged, spec)

return yibao
