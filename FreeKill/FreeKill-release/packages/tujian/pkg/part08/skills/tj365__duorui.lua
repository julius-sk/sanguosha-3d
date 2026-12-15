-- General: 神张辽 (tj365__shenzhangliao)
-- Skill: 夺锐 (tj365__duorui)
-- adapted from tenyear/pkg/tenyear_sp/skills/duorui.lua

local duorui = fk.CreateSkill {
  name = "tj365__duorui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj365__duorui"] = "夺锐",
  [":tj365__duorui"] = "锁定技，当你对其他角色造成伤害时，你废除其一个装备栏直到你的下个出牌阶段开始，若有装备牌因此进入弃牌堆，你获得该牌的效果直到你的下个出牌阶段结束。",

  ["#tj365__duorui-abort"] = "夺锐：废除 %dest 一个装备栏",

}

duorui:addEffect(fk.DamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duorui.name) and
      data.to ~= player and not data.to.dead and #data.to:getAvailableEquipSlots() > 0
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = duorui.name,
      choices = data.to:getAvailableEquipSlots(),
      prompt = "#tj365__duorui-abort::"..data.to.id,
    })
    local equips = data.to:getEquipments(Util.convertSubtypeAndEquipSlot(choice))
    room:abortPlayerArea(data.to, choice)
    if player.dead then return end
    if not data.to.dead then
      room:addTableMark(player, duorui.name, { data.to.id, choice })
    end
    -- equips thrown into the discard pile by the abort: gain their effects (equip skills)
    for _, id in ipairs(equips) do
      if room:getCardArea(id) == Card.DiscardPile then
        local card = Fk:getCardById(id)
        if card.type == Card.TypeEquip then
          ---@cast card EquipCard
          for _, skill in ipairs(card:getEquipSkills(player)) do
            if not player:hasSkill(skill.name, true) then
              room:handleAddLoseSkills(player, skill.name, nil, false, true)
              room:addTableMarkIfNeed(player, "tj365__duorui_skills", skill.name)
              if player.phase == Player.Play then
                -- gained during a play phase: lasts until the end of the NEXT play phase
                room:addTableMarkIfNeed(player, "tj365__duorui_new-phase", skill.name)
              end
            end
          end
        end
      end
    end
  end,
})

duorui:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:getMark(duorui.name) ~= 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local mark = player:getMark(duorui.name)
    room:setPlayerMark(player, duorui.name, 0)
    for _, dat in ipairs(mark) do
      local p = room:getPlayerById(dat[1])
      if p and not p.dead then
        room:resumePlayerArea(p, dat[2])
      end
    end
  end,
})

duorui:addEffect(fk.EventPhaseEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      #player:getTableMark("tj365__duorui_skills") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local keep = player:getTableMark("tj365__duorui_new-phase")
    local lose = table.filter(player:getTableMark("tj365__duorui_skills"), function(name)
      return not table.contains(keep, name)
    end)
    room:setPlayerMark(player, "tj365__duorui_skills", #keep > 0 and keep or 0)
    if #lose > 0 then
      -- do not remove a skill still provided by an equip the player really wears
      lose = table.filter(lose, function(name)
        return not table.find(player:getCardIds("e"), function(id)
          local c = player:getVirtualEquip(id) or Fk:getCardById(id)
          return c.type == Card.TypeEquip and table.find(c:getEquipSkills(player), function(s)
            return s.name == name
          end) ~= nil
        end)
      end)
      if #lose > 0 then
        room:handleAddLoseSkills(player, "-" .. table.concat(lose, "|-"), nil, false, true)
      end
    end
  end,
})

return duorui
