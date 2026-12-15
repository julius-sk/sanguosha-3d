-- General: 谋曹真曹休 (tj090__moucaozhencaoxiu) / Skill: 精骑
-- original
local jingqi = fk.CreateSkill {
  name = "tj090__jingqi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj090__jingqi"] = "精骑",
  [":tj090__jingqi"] = "锁定技，你计算与其他角色的距离-X（X为你装备区里的牌数）；当造成或受到伤害后，你将牌堆或弃牌堆中随机一张你空置装备栏对应副类别的装备牌置入你的装备区。",
}

jingqi:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(jingqi.name) then
      return -#from:getCardIds("e")
    end
  end,
})

local function findEquips(player)
  local room = player.room
  local ids = {}
  for _, id in ipairs(room.draw_pile) do
    local card = Fk:getCardById(id)
    if card.type == Card.TypeEquip and player:hasEmptyEquipSlot(card.sub_type) and
      player:canMoveCardIntoEquip(id, false) then
      table.insert(ids, id)
    end
  end
  for _, id in ipairs(room.discard_pile) do
    local card = Fk:getCardById(id)
    if card.type == Card.TypeEquip and player:hasEmptyEquipSlot(card.sub_type) and
      player:canMoveCardIntoEquip(id, false) then
      table.insert(ids, id)
    end
  end
  return ids
end

local spec = {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jingqi.name) and #findEquips(player) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = findEquips(player)
    if #ids == 0 then return end
    room:moveCardIntoEquip(player, table.random(ids), jingqi.name, false, player)
  end,
}

jingqi:addEffect(fk.Damage, spec)
jingqi:addEffect(fk.Damaged, spec)

return jingqi
