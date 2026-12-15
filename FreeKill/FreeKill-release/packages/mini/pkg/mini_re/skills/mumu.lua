local mumu = fk.CreateSkill{
  name = "mini__mumu",
}

Fk:loadTranslationTable{
  ["mini__mumu"] = "穆穆",
  [":mini__mumu"] = "出牌阶段开始时，你可以选择一项：1.弃置场上一张装备牌，本阶段使用【杀】次数上限+1；获得场上一张装备牌。",

  ["mini__mumu_discard"] = "弃置场上一张装备牌，出杀次数+1",
  ["mini__mumu_prey"] = "获得场上一张装备牌",
  ["#mini__mumu-discard"] = "穆穆：选择一名角色，弃置其一张装备",
  ["#mini__mumu-prey"] = "穆穆：选择一名角色，获得其一张装备",

  ["$mini__mumu1"] = "万众和睦，才是王道。",
  ["$mini__mumu2"] = "言谢难述恩深，一曲权表心意。",
}

mumu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mumu.name) and player.phase == Player.Play and
      table.find(player.room.alive_players, function (p)
        return #p:getCardIds("e") > 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "mini__mumu_discard", "mini__mumu_prey", "Cancel" },
      skill_name = mumu.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = string.sub(choice, 12) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local targets = table.filter(room.alive_players, function(p)
      return #p:getCardIds("e") > 0
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = mumu.name,
      prompt = "#mini__mumu-"..choice,
      cancelable = false,
    })[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "e",
      skill_name = mumu.name,
    })
    if choice == "discard" then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", 1)
      room:throwCard(id, mumu.name, to, player)
    else
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, mumu.name, nil, true, player)
    end
  end,
})

return mumu
