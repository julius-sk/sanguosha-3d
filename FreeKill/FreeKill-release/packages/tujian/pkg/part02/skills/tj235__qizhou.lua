-- General: 贺齐 (tj235__heqi) / Skill: 绮胄 (tj235__qizhou)
-- adapted from ol/pkg/xinghe/skills/qizhou.lua (FreeKill community package, GPL-3.0)
-- 戎甲置入的牌现在真的在装备区里（空白装备的实体牌），直接按装备区的牌计算。
local qizhou = fk.CreateSkill{
  name = "tj235__qizhou",
  tags = { Skill.Compulsory },
  related_skills = { "tj235__duanbing", "tj235__yingzi", "tj235__dangchen", "tj235__fenwei" },
}

Fk:loadTranslationTable{
  ["tj235__qizhou"] = "绮胄",
  [":tj235__qizhou"] = "锁定技，你根据装备区里牌的花色数获得以下技能：1种或以上：“短兵”；2种或以上：“英姿”；3种或以上：“荡尘”；4种：“奋威”。",
}

local skill_list = { "tj235__duanbing", "tj235__yingzi", "tj235__dangchen", "tj235__fenwei" }

---@param player ServerPlayer
local function qizhouChange(player)
  local room = player.room
  local suits = {}
  for _, id in ipairs(player:getCardIds("e")) do
    table.insertIfNeed(suits, Fk:getCardById(id).suit)
  end
  table.removeOne(suits, Card.NoSuit)
  local skills = player:getTableMark("tj235__qizhou_skills")
  local changes = {}
  for i, s in ipairs(skill_list) do
    if #suits >= i then
      if not table.contains(skills, s) and not player:hasSkill(s, true) then
        table.insert(skills, s)
        table.insert(changes, s)
      end
    elseif table.contains(skills, s) then
      table.removeOne(skills, s)
      table.insert(changes, "-"..s)
    end
  end
  room:setPlayerMark(player, "tj235__qizhou_skills", #skills > 0 and skills or 0)
  if #changes > 0 then
    room:handleAddLoseSkills(player, table.concat(changes, "|"), nil, false, true)
  end
end

qizhou:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(qizhou.name) then
      for _, move in ipairs(data) do
        if move.to == player and (move.toArea == Card.PlayerEquip or move.toArea == Card.PlayerSpecial) then
          return true
        end
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerSpecial then
              return true
            end
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    qizhouChange(player)
  end,
})

qizhou:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    qizhouChange(player)
  end
end)

qizhou:addEffect(fk.GameStart, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(qizhou.name)
  end,
  on_refresh = function(self, event, target, player, data)
    qizhouChange(player)
  end,
})

qizhou:addLoseEffect(function (self, player, is_death)
  local skills = player:getTableMark("tj235__qizhou_skills")
  if #skills > 0 then
    local room = player.room
    room:setPlayerMark(player, "tj235__qizhou_skills", 0)
    room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"), nil, false, true)
  end
end)

return qizhou
