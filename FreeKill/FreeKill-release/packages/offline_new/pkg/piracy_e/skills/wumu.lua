local wumu = fk.CreateSkill {
  name = "wumu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wumu"] = "武穆",
  [":wumu"] = "限定技，出牌阶段，你可以令所有与你势力不同的角色本回合非锁定技失效，然后你可将一张牌当无距离限制的任意【杀】使用，" ..
  "若为红色，则此【杀】不可被响应。",

  ["#wumu-active"] = "武穆：你可令所有与你势力不同的角色本回合非锁定技失效，然后可转化一张【杀】",
  ["@@wumu_invalid-turn"] = "武穆",
  ["#wumu-slash"] = "武穆：你可将一张牌当任意【杀】使用，若为红色则不可被响应",
}

wumu:addEffect("active", {
  prompt = "#wumu-active",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedSkillTimes(wumu.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function (self, room, effect)
    local player = effect.from
    local enemies = table.filter(room.alive_players, function (p)
      return p.kingdom ~= player.kingdom
    end)

    if #enemies > 0 then
      room:doIndicate(player, enemies)
      table.forEach(enemies, function (p)
        room:setPlayerMark(p, "@@wumu_invalid-turn", 1)
        room:setPlayerMark(p, MarkEnum.UncompulsoryInvalidity .. "-turn", 1)
      end)
    end

    local slashes = table.filter(Fk:getAllCardNames("b"), function (name)
      return name == "slash" or name:endsWith("__slash")
    end)
    if #slashes == 0 then
      return false
    end

    local use = room:askToUseVirtualCard(
      player,
      {
        name = slashes,
        card_filter = {
          n = 1,
          pattern = ".",
        },
        skill_name = wumu.name,
        extra_data = { bypass_distances = true },
        skip = true,
        prompt = "#wumu-slash",
      }
    )

    if use then
      if use.card.color == Card.Red then
        use.disresponsiveList = room.players
      end

      room:useCard(use)
    end
  end,
})

return wumu
