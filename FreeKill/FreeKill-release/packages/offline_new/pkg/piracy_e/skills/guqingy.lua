local guqing = fk.CreateSkill {
  name = "guqingy",
  derived_piles = "banzhao_zhao",
}

Fk:loadTranslationTable{
  ["guqingy"] = "孤擎",
  [":guqingy"] = "其他角色的出牌阶段开始前，其可以将一张牌置于你的武将牌上，称为“诏”，然后其跳过此阶段，" ..
  "并令你于此回合结束后执行一个额外的回合。",

  ["#guqingy-give"] = "孤擎：你可将一张牌置为 %src 的“诏”，跳过出牌阶段并令其获得额外回合",
}

guqing:addEffect(fk.EventPhaseChanging, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return
      target ~= player and
      data.phase == Player.Play and
      not data.skipped and
      target:isAlive() and
      player:hasSkill(guqing.name) and
      not target:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local ids = player.room:askToCards(
      target,
      {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = guqing.name,
        prompt = "#guqingy-give:" .. player.id,
      }
    )

    if #ids == 1 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player:addToPile("banzhao_zhao", event:getCostData(self).cards, true, guqing.name, target)
    data.skipped = true
    if player:isAlive() then
      player:gainAnExtraTurn(true, guqing.name)
    end
  end,
})

return guqing
