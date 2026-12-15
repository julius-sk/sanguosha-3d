
local dianweiy = fk.CreateSkill {
  name = "dianweiy",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["dianweiy"] = "殿威",
  [":dianweiy"] = "锁定技，准备阶段，你视为对装备区里没有牌的其他角色使用一张【杀】，然后弃置装备区里有牌的其他角色各一张装备区里的牌。",

  ["#dianweiy-discard"] = "殿威：弃置 %dest 一张装备",
}

dianweiy:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dianweiy.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player), function (p)
      return #p:getCardIds("e") == 0
    end)
    if #targets > 0 then
      room:useVirtualCard("slash", nil, player, targets, dianweiy.name, true)
      if player.dead then return end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if #p:getCardIds("e") > 0 then
        local card = room:askToChooseCard(player, {
          target = p,
          flag = "e",
          skill_name = dianweiy.name,
          prompt = "#dianweiy-discard::"..p.id,
        })
        room:throwCard(card, dianweiy.name, p, player)
        if player.dead then return end
      end
    end
  end,
})

return dianweiy
