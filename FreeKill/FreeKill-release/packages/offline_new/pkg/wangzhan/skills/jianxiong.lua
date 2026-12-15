
local jianxiong = fk.CreateSkill{
  name = "wzzz__jianxiong",
  dynamic_desc = function (self, player, lang)
    if player:getMark("shuzhi") == self.name then
      return "wzzz__jianxiong_limited"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__jianxiong"] = "奸雄",
  [":wzzz__jianxiong"] = "当你受到伤害后，你可以获得对你造成伤害的牌并摸一张牌。",

  [":wzzz__jianxiong_limited"] = "限定技，当你受到伤害后，你可以获得对你造成伤害的牌并摸一张牌。",

  ["$wzzz__jianxiong1"] = "日月之行，若出其中。",
  ["$wzzz__jianxiong2"] = "星汉灿烂，若出其里。",
}

jianxiong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jianxiong.name) and
      (player:getMark("shuzhi") ~= jianxiong.name or player:usedSkillTimes(jianxiong.name, Player.HistoryGame) == 0)
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jianxiong.name,
    }) then
      event:setCostData(self, { anim_type = player:getMark("shuzhi") ~= jianxiong.name and "masochism" or "big" })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    if data.card and player.room:getCardArea(data.card) == Card.Processing then
      player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, jianxiong.name)
    end
    if not player.dead then
      player:drawCards(1, jianxiong.name)
    end
  end,
})

return jianxiong
