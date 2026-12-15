-- General: 界吕布 (tj270__jielvbu) / Skill: 狂战 (tj270__kuangzhan)
-- 图鉴原创（官方「狂战」是拼点技，文字完全不同）
local kuangzhan = fk.CreateSkill{
  name = "tj270__kuangzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj270__kuangzhan"] = "狂战",
  [":tj270__kuangzhan"] = "锁定技，你计算与其他角色的距离﹣1。当你受到1点伤害后，伤害来源随机弃置一张牌（优先装备区），然后你摸一张牌。",
}

kuangzhan:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(kuangzhan.name) then return -1 end
  end,
})

kuangzhan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuangzhan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if from and not from.dead then
      local equips = table.filter(from:getCardIds("e"), function(id) return not from:prohibitDiscard(id) end)
      local hands = table.filter(from:getCardIds("h"), function(id) return not from:prohibitDiscard(id) end)
      local pool = #equips > 0 and equips or hands
      if #pool > 0 then
        room:throwCard(table.random(pool), kuangzhan.name, from, from)
      end
    end
    if not player.dead then
      player:drawCards(1, kuangzhan.name)
    end
  end,
})

return kuangzhan
