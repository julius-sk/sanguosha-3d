local xiangxing = fk.CreateSkill {
  name = "xiangxing",
  tags = { Skill.Compulsory },
  related_skills = { "ex__yingzi", "ex__biyue" },
}

Fk:loadTranslationTable{
  ["xiangxing"] = "相形",
  [":xiangxing"] = "锁定技，其他角色视为拥有〖英姿〗〖闭月〗。",
}

xiangxing:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player)) do
    room:handleAddLoseSkills(p, "ex__yingzi|ex__biyue", nil, false, true)
  end
end)

xiangxing:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player)) do
    room:handleAddLoseSkills(p, "-ex__yingzi|-ex__biyue", nil, false, true)
  end
end)


return xiangxing
