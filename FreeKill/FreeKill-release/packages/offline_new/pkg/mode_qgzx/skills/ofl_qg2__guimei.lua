
local guimei = fk.CreateSkill {
  name = "ofl_qg2__guimei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg2__guimei"] = "鬼魅",
  [":ofl_qg2__guimei"] = "锁定技，你登场时将手牌摸至十张。当你的武将牌翻面时，防止之。"..
  "你跳过摸牌阶段时，摸一张牌；你跳过出牌阶段时，本回合所有手牌不计入上限。",
}

guimei:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(guimei.name) and
      data.num < 10
  end,
  on_use = function (self, event, target, player, data)
    data.num = 10
  end,
})

guimei:addEffect(fk.BeforeTurnOver, {
  anim_type = "defensive",
  on_use = function (self, event, target, player, data)
    data.prevented = true
  end,
})

guimei:addEffect(fk.EventPhaseSkipped, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(guimei.name) and
      (data.phase == Player.Draw or data.phase == Player.Play)
  end,
  on_use = function (self, event, target, player, data)
    if data.phase == Player.Draw then
      player:drawCards(1, guimei.name)
    elseif data.phase == Player.Play then
      player.room:setPlayerMark(player, "ofl_qg2__guimei-turn", 1)
    end
  end,
})

guimei:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return player:getMark("ofl_qg2__guimei-turn") > 0
  end,
})

return guimei
