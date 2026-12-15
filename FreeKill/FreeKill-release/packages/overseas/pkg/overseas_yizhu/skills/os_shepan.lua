local shepan = fk.CreateSkill {
  name = "os__shepan"
}

Fk:loadTranslationTable{
  ["os__shepan"] = "慑叛",
  [":os__shepan"] = "每回合限一次，当你成为其他角色使用牌的目标时，你可以选择一项：1.摸一张牌；" ..
  "2.将其区域内一张牌置于牌堆顶，然后若你与其手牌数相同，则此技能视为未发动过，且你可以令此牌对你无效。",

  ["os__shepan_put"] = "将其区域内一张牌置于牌堆顶",
  ["#os__shepan"] = "慑叛：%dest 对你使用%arg，你可以选择一项",
  ["#os__shepan_nullify"] = "慑叛：是否令%arg对你无效？",

  ["$os__shepan1"] = "遣五军案大道发还，贼望必喜而轻敌。",
  ["$os__shepan2"] = "以所获铠马驰环城，贼见必怒而失智。",
}

shepan:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(shepan.name) and
      player:usedSkillTimes(shepan.name) < 1 and
      data.from ~= player
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local choices = { "draw1" }
    if not from:isAllNude() then
      table.insert(choices, "os__shepan_put")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = shepan.name,
      prompt = "#os__shepan::" .. data.from.id..":"..data.card:toLogString(),
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    local room = player.room
    local from = data.from
    if choice == "draw1" then
      player:drawCards(1, shepan.name)
    else
      local id = room:askToChooseCard(player, {
        target = from,
        flag = "hej",
        skill_name = shepan.name,
      })
      room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, shepan.name, nil, false, player)
    end
    if player:getHandcardNum() == from:getHandcardNum() then
      player:clearSkillHistory(shepan.name)
      if room:askToSkillInvoke(player, {
        skill_name = shepan.name,
        prompt = "#os__shepan_nullify:::" .. data.card:toLogString(),
      }) then
        data:setNullified(player)
      end
    end
  end,
})

return shepan
