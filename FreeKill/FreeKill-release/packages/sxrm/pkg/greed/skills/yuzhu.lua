
local yuzhu = fk.CreateSkill {
  name = "yuzhu",
  add_skills = { "#nioh_shield_skill", "#eight_diagram_skill", "#vine_skill", "#qinggang_sword_skill" }
}

Fk:loadTranslationTable{
  ["yuzhu"] = "鬻主",
  [":yuzhu"] = "每轮开始时，你可以选择两名角色，本轮内：其中一名角色视为同时装备【仁王盾】【八卦阵】【藤甲】且每受到1点伤害后交给你和来源各一张牌；"..
  "另一名角色视为装备【青釭剑】。",

  ["#yuzhu-choose"] = "鬻主：选择两名角色，前者视为装备【仁王盾】【八卦阵】【藤甲】，后者视为装备【青釭剑】",
  ["@@yuzhu1-round"] = "鬻主 盾",
  ["@@yuzhu2-round"] = "鬻主 剑",
  ["#yuzhu-give"] = "鬻主：请交给 %dest 一张牌",
}

yuzhu:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuzhu.name) and
      #player.room:getAlivePlayers(false) > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getAlivePlayers(false),
      min_num = 2,
      max_num = 2,
      prompt = "#yuzhu-choose",
      skill_name = yuzhu.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    room:setPlayerMark(player, "yuzhu-round", tos)
    room:addPlayerMark(tos[1], "@@yuzhu1-round", 1)
    room:addPlayerMark(tos[2], "@@yuzhu2-round", 1)
  end,
})

yuzhu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function (self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yuzhu.name) and
      player:getMark("yuzhu-round") ~= 0 and
      player:getTableMark("yuzhu-round")[1] == target and
      not target:isNude()
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = yuzhu.name,
      pattern = target == player and ".|.|.|equip" or ".",
      prompt = "#yuzhu-give::"..player.id,
      cancelable = false,
    })
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, yuzhu.name, nil, false, target)
    end
    if not target:isNude() and data.from and not data.from.dead then
      card = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = yuzhu.name,
        pattern = target == data.from and ".|.|.|equip" or ".",
        prompt = "#yuzhu-give::"..data.from.id,
        cancelable = false,
      })
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, data.from, fk.ReasonGive, yuzhu.name, nil, false, target)
      end
    end
  end,
})

yuzhu:addEffect("filter", {
  skill_filter = function (self, player)
    local skills = {}
    if player:getMark("@@yuzhu1-round") > 0 then
      skills = { "#nioh_shield_skill", "#eight_diagram_skill", "#vine_skill" }
    end
    if player:getMark("@@yuzhu2-round") > 0 then
      table.insert(skills, "#qinggang_sword_skill")
    end
    return skills
  end,
})

yuzhu:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    if player:getMark("@@yuzhu2-round") > 0 then
      return 2
    end
  end,
})

return yuzhu
