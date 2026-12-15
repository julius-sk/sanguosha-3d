local wd__jianbi = fk.CreateSkill {
  name = "wd__jianbi"
}

Fk:loadTranslationTable{
  ['wd__jianbi'] = '坚壁',
  ['#jianbi-choose'] = '坚壁：你可以令此%arg对至多%arg2个目标无效',
  [':wd__jianbi'] = '当锦囊牌指定包括你的多个目标时，你可以令此牌对至多X+1个目标无效（X为你已损失体力值）。',
}

wd__jianbi:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__jianbi.name) and data.card.type == Card.TypeTrick and #AimGroup:getAllTargets(data.tos) > 1
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = AimGroup:getAllTargets(data.tos),
      min_num = 1,
      max_num = 1 + player:getLostHp(),
      prompt = "#jianbi-choose:::" .. data.card:toLogString() .. ":" .. (1 + player:getLostHp()),
      skill_name = wd__jianbi.name,
      cancelable = true
    })
    if #tos > 0 then
      event:setCostData(skill, tos)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    table.insertTable(data.nullifiedTargets, event:getCostData(skill))
  end,
})

return wd__jianbi
