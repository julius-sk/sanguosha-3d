
local shifeng = fk.CreateSkill {
  name = "ofl__shifeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__shifeng"] = "释锋",
  [":ofl__shifeng"] = "锁定技，当武器和进攻坐骑进入你的装备区时，改为弃置此牌，并随机获得一个"..
  "<a href='ofl_shifeng_skills'>“天发神谶”技能</a>。",

  ["ofl_shifeng_skills"] = ""..
  "<a href=':yinghun'>英魂</a> <a href=':hongde'>弘德</a> <a href=':bingyi'>秉壹</a> <a href=':guanwei'>观微</a> <br>"..
  "<a href=':bizheng'>弼政</a> <a href=':nos__anguo'>安国</a> <a href=':shelie'>涉猎</a> <a href=':wengua'>问卦</a> <br>"..
  "<a href=':botu'>博图</a> <a href=':ex__zhiheng'>制衡</a> <a href=':mobile__jiexun'>诫训</a> <a href=':xiashu'>下书</a> <br>"..
  "<a href=':ex__jieyin'>结姻</a> <a href=':ol_ex__dimeng'>缔盟</a> <a href=':guanchao'>观潮</a> <a href=':jueyan'>决堰</a> <br>"..
  "<a href=':lanjiang'>澜疆</a> <a href=':re__anxu'>安恤</a>",
}

local shifeng_skills = {
  "yinghun", "hongde", "bingyi", "guanwei", "bizheng", "nos__anguo", "shelie", "wengua",
  "botu", "ex__zhiheng", "mobile__jiexun", "xiashu", "ex__jieyin", "ol_ex__dimeng", "guanchao", "jueyan",
  "lanjiang", "re__anxu",
}

shifeng:addEffect(fk.BeforeCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shifeng.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.sub_type == Card.SubtypeWeapon or info.beforeCard.sub_type == Card.SubtypeOffensiveRide then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    local new_data = {}
    for _, dat in ipairs(data) do
      local new_move = {}
      if #dat.moveInfo > 0 then
        local orig_info, new_info, destruct_ids = {}, {}, {}
        for i = 1, #dat.moveInfo do
          local info = dat.moveInfo[i]
          if room:getCardArea(info.cardId) == info.fromArea and room:getCardOwner(info.cardId) == dat.from then
            if dat.to == player and dat.toArea == Card.PlayerEquip then
              local card = Fk:getCardById(info.cardId)
              local will_destruct = card.sub_type == Card.SubtypeWeapon or card.sub_type == Card.SubtypeOffensiveRide
              if will_destruct then
                table.insert(destruct_ids, info.cardId)
                table.insert(new_info, info)
              else
                table.insert(orig_info, info)
              end
            else
              table.insert(orig_info, info)
            end
          end
        end
        dat.moveInfo = orig_info
        if #new_info > 0 then
          n = n + #new_info
          new_move = { ---@type MoveCardsDataSpec
            moveInfo = new_info,
            from = dat.from,
            to = nil,
            toArea = Card.DiscardPile,
            moveReason = fk.ReasonDiscard,
            proposer = dat.proposer,
            skillName = dat.skillName,
            moveVisible = true,
          }
        end
      end
      if next(new_move) then
        table.insert(new_data, new_move)
      end
    end
    if next(new_data) then
      table.insertTable(data, new_data)
    end
    for i = #data, 1, -1 do
      local dat = data[i]
      if #dat.moveInfo == 0 then
        table.remove(data, i)
      end
    end
    if n > 0 then
      local skills = table.filter(shifeng_skills, function (s)
        return not player:hasSkill(s, true)
      end)
      room:handleAddLoseSkills(player, room:tableRandomPick(skills, n))
    end
  end,
})

return shifeng