-- General: 界张角 (tj283__jiezhangjiao)
-- Skill: 黄天 (tj283__huangtian)
-- adapted from ol/pkg/ol_ex/skills/huangtian.lua (GPL-3.0)
local huangtian = fk.CreateSkill {
  name = "tj283__huangtian",
  tags = { Skill.Lord },
  attached_skill_name = "tj283__huangtian_active&",
}

Fk:loadTranslationTable {
  ["tj283__huangtian"] = "黄天",
  [":tj283__huangtian"] = "主公技，其他势力角色的出牌阶段限一次，该角色可以将一张【闪】、【闪电】或黑桃手牌交给你；你获得其他群势力角色使用或打出的闪，每回合限一张。",
}

huangtian:addAcquireEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    if p.kingdom ~= "qun" then -- 用户 2026-12-11 裁定：「其他势力角色」指非群势力角色
      room:handleAddLoseSkills(p, "tj283__huangtian_active&", nil, false, true)
    else
      room:handleAddLoseSkills(p, "-tj283__huangtian_active&", nil, false, true)
    end
  end
end)

huangtian:addEffect(fk.AfterPropertyChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player.kingdom ~= "qun" and table.find(room.alive_players, function (p)
      return p ~= player and p:hasSkill(huangtian.name, true)
    end) then
      room:handleAddLoseSkills(player, huangtian.attached_skill_name, nil, false, true)
    else
      room:handleAddLoseSkills(player, "-" .. huangtian.attached_skill_name, nil, false, true)
    end
  end,
})

-- you obtain a Jink used or played by another Qun character, one per turn
local jink_spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huangtian.name) and target ~= player and target.kingdom == "qun" and
      data.card.trueName == "jink" and player:getMark("tj283__huangtian_jink-turn") == 0 and
      table.find(Card:getIdList(data.card), function (id)
        return player.room:getCardArea(id) == Card.Processing
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj283__huangtian_jink-turn", 1)
    local ids = table.filter(Card:getIdList(data.card), function (id)
      return room:getCardArea(id) == Card.Processing
    end)
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, huangtian.name)
    end
  end,
}
huangtian:addEffect(fk.CardUseFinished, jink_spec)
huangtian:addEffect(fk.CardRespondFinished, jink_spec)

return huangtian
