-- General: 谋刘谌 (tj135__mouliuchen) / Skill: 拒降 (tj135__jujiang)
-- original
local jujiang = fk.CreateSkill {
  name = "tj135__jujiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj135__jujiang"] = "拒降",
  [":tj135__jujiang"] = "锁定技，当你成为伤害牌的目标后，使用者需交给你一张非基本牌，否则此伤害牌对你无效。",

  ["#tj135__jujiang-give"] = "拒降：你需交给 %src 一张非基本牌，否则 %arg 对其无效",
}

jujiang:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jujiang.name) and data.card.is_damage_card and
      data.from ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if from and not from.dead and not from:isNude() then
      local cards = room:askToCards(from, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        pattern = ".|.|.|.|.|^basic",
        skill_name = jujiang.name,
        prompt = "#tj135__jujiang-give:"..player.id.."::"..data.card:toLogString(),
        cancelable = true,
      })
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, jujiang.name, nil, true, from)
        return
      end
    end
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    table.insertIfNeed(data.use.nullifiedTargets, player)
  end,
})

return jujiang
