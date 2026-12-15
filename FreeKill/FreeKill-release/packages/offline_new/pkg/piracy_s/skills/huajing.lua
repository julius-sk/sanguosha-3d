
local huajing = fk.CreateSkill {
  name = "ofl__huajing",
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) < 6 then
      return "ofl__huajing_inner:"..(6 - player:getMark(self.name))
    else
      return "dummyskill"
    end
  end,
}

Fk:loadTranslationTable{
  ["ofl__huajing"] = "化境",
  [":ofl__huajing"] = "回合开始时，你可以声明至多X种武器牌名（X初始为6），本回合你视为拥有声明的武器牌技能且你的攻击范围+X。",

  [":ofl__huajing_inner"] = "回合开始时，你可以声明至多X种武器牌名（X初始为6，当前为%arg），本回合你视为拥有声明的武器牌技能且你的攻击范围+X。",

  ["#ofl__huajing-invoke"] = "化境：声明至多%arg种武器牌名，本回合视为拥有其技能且增加等量攻击范围",
  ["@$ofl__huajing-turn"] = "化境",
}

local U = require "packages.utility.utility"

huajing:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huajing.name) and
      player:getMark(huajing.name) < 6
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = table.filter(Fk:getAllCardNames("e"), function (name)
      return Fk:cloneCard(name).sub_type == Card.SubtypeWeapon
    end)
    local n = 6 - player:getMark(huajing.name)
    local choice = U.askForChooseCardNames(room, player, choices, 1, n, huajing.name,
      "#ofl__huajing-invoke:::"..n, nil, true)
    if #choice > 0 then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choice
    room:setPlayerMark(player, "@$ofl__huajing-turn", choices)
    local skills = {}
    for _, choice in ipairs(choices) do
      if Fk:cloneCard(choice).equip_skill then
        local skill = Fk:cloneCard(choice).equip_skill.name
        if not player:hasSkill(skill, true) then
          table.insert(skills, skill)
        end
      end
    end
    if #skills > 0 then
      room:handleAddLoseSkills(player, table.concat(skills, "|"), nil, false, true)
      room.logic:getCurrentEvent():findParent(GameEvent.Turn, true):addCleaner(function()
        room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"), nil, false, true)
      end)
    end
  end,
})

huajing:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return #from:getTableMark("@$ofl__huajing-turn")
  end,
})

huajing:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, huajing.name, 0)
end)

return huajing
