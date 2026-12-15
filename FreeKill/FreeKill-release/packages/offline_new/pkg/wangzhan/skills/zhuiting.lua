
local zhuiting = fk.CreateSkill {
  name = "wzzz__zhuiting",
  tags = { Skill.Lord },
  attached_skill_name = "wzzz__zhuiting_viewas&",
}

Fk:loadTranslationTable{
  ["wzzz__zhuiting"] = "坠廷",
  [":wzzz__zhuiting"] = "主公技，当一张锦囊牌对你生效前，其他群势力或魏势力角色可以将一张与此牌颜色相同的手牌当【无懈可击】使用；"..
  "本局进入鏖战阶段后，你须执行的鏖战效果改为：弃置两张牌（不足则全弃，无牌则不弃）。",
}

zhuiting:addEffect(fk.AfterPropertyChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if (player.kingdom == "qun" or player.kingdom == "wei") and table.find(room.alive_players, function (p)
      return p ~= player and p:hasSkill(zhuiting.name, true)
    end) then
      room:handleAddLoseSkills(player, zhuiting.attached_skill_name, nil, false, true)
    else
      room:handleAddLoseSkills(player, "-" .. zhuiting.attached_skill_name, nil, false, true)
    end
  end,
})

zhuiting:addAcquireEffect(function(self, player)
  local room = player.room
  for _, p in ipairs(room.alive_players) do
    if p ~= player then
      local oper = (p.kingdom == "qun" or p.kingdom == "wei") and "" or "-"
      room:handleAddLoseSkills(p, oper .. zhuiting.attached_skill_name, nil, false, true)
    end
  end
end)

return zhuiting
