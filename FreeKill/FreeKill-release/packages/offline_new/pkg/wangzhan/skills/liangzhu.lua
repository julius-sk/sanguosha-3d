
local liangzhu = fk.CreateSkill {
  name = "wzzz__liangzhu",
  dynamic_desc = function (self, player, lang)
    if player:getMark("wzzz__yuanding") == self.name then
      return "wzzz__liangzhu_limited"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__liangzhu"] = "良助",
  [":wzzz__liangzhu"] = "每回合限一次，当一名角色于其出牌阶段内不因〖结姻〗回复体力后，你可以摸一张牌或令其摸两张牌。",

  [":wzzz__liangzhu_limited"] = "限定技，当一名角色于其出牌阶段内不因〖结姻〗回复体力后，你可以摸一张牌或令其摸两张牌。",

  ["wzzz__liangzhu_draw2"] = "%dest摸两张牌",

  ["$wzzz__liangzhu1"] = "助君得胜战，跃马提缨枪！",
  ["$wzzz__liangzhu2"] = "平贼成君业，何惜上沙场！",
}

liangzhu:addEffect(fk.HpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(liangzhu.name) and target.phase == Player.Play and
      data.skillName ~= "ex__jieyin" and
      ((player:getMark("wzzz__yuanding") ~= liangzhu.name and player:usedSkillTimes(liangzhu.name, Player.HistoryTurn) == 0) or
      player:usedSkillTimes(liangzhu.name, Player.HistoryGame) == 0)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1", "Cancel" }
    if not target.dead then
      table.insert(choices, 2, "wzzz__liangzhu_draw2::"..target.id)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = liangzhu.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = choice ~= "draw1" and { target } or {}, choice = choice,
        anim_type = player:getMark("wzzz__yuanding") ~= liangzhu.name and "support" or "big" })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    if choice == "draw1" then
      player:drawCards(1, liangzhu.name)
    else
      target:drawCards(2, liangzhu.name)
    end
  end,
})

return liangzhu
