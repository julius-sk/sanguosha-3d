-- General: 张绣 (tj293__zhangxiu) / Skill: 战反
-- original
-- NOTE: "占有其装备区" is approximated: the occupied player's equipment skills stop working
-- for them and work for you instead. Attack range / horse distance are not transferred.
local zhanfan = fk.CreateSkill {
  name = "tj293__zhanfan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj293__zhanfan"] = "战反",
  [":tj293__zhanfan"] = "锁定技 ，当你受到伤害后，若伤害来源没有装备防具，你令其失去一点体力。当你每轮首次对一名其他角色造成伤害后，你占有其装备区直到其下次对你造成伤害。",
  ["@@tj293__zhanfan"] = "战反 被占装备",
}

local MARK = "tj293__zhanfan_occupier"

zhanfan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanfan.name) and data.from and not data.from.dead and
      #data.from:getEquipments(Card.SubtypeArmor) == 0
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(data.from, 1, zhanfan.name)
  end,

  -- the occupation ends when the occupied player damages you
  can_refresh = function(self, event, target, player, data)
    return target == player and data.from and table.contains(data.from:getTableMark(MARK), player.id)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(data.from, MARK, player.id)
    if #data.from:getTableMark(MARK) == 0 then
      room:setPlayerMark(data.from, "@@tj293__zhanfan", 0)
    end
  end,
})

zhanfan:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhanfan.name) and data.to ~= player and not data.to.dead and
      not table.contains(data.to:getTableMark(MARK), player.id) then
      local first = player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player and e.data.to ~= player
      end, Player.HistoryRound)[1]
      return first and first.data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(data.to, MARK, player.id)
    room:setPlayerMark(data.to, "@@tj293__zhanfan", 1)
  end,
})

zhanfan:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    if #from:getTableMark(MARK) == 0 then return false end
    local skel = skill:getSkeleton()
    return skel ~= nil and skel.attached_equip ~= nil
  end,
})

zhanfan:addEffect("filter", {
  skill_filter = function(self, player)
    local skills = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player and table.contains(p:getTableMark(MARK), player.id) then
        for _, id in ipairs(p:getCardIds("e")) do
          local card = Fk:getCardById(id)
          if card.type == Card.TypeEquip then
            for _, s in ipairs(card:getEquipSkills(p)) do
              table.insertIfNeed(skills, s.name)
            end
          end
        end
      end
    end
    if #skills > 0 then return skills end
  end,
})

zhanfan:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return target ~= player and table.contains(player:getTableMark(MARK), target.id)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(player, MARK, target.id)
    if #player:getTableMark(MARK) == 0 then
      room:setPlayerMark(player, "@@tj293__zhanfan", 0)
    end
  end,
})

return zhanfan
