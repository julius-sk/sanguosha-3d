local qinyin = fk.CreateSkill({
  name = "ofl__qinyin",
})

Fk:loadTranslationTable{
  ["ofl__qinyin"] = "琴音",
  [":ofl__qinyin"] = "回合结束时，你可以重铸至少两张手牌，然后令所有其他角色各失去1点体力或各回复1点体力。",

  ["#ofl__qinyin-invoke"] = "琴音：重铸至少两张手牌，然后令其他角色各失去或回复1点体力",
  ["#ofl__qinyin-choice"] = "琴音：令其他角色各失去或回复1点体力",
}

qinyin:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qinyin.name) and
      player:getHandcardNum() > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 2,
      max_num = 999,
      include_equip = false,
      skill_name = qinyin.name,
      prompt = "#ofl__qinyin-invoke",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:recastCard(cards, player, qinyin.name)
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local choice = room:askToChoice(player, {
      choices = { "loseHp", "recover" },
      skill_name = qinyin.name,
      prompt = "#ofl__qinyin-choice",
    })
    if choice == "recover" then
      room:notifySkillInvoked(player, qinyin.name, "support", room:getOtherPlayers(player))
      player:broadcastSkillInvoke(qinyin.name, 2)
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if not p.dead then
          room:recover{
            who = p,
            num = 1,
            recoverBy = player,
            skillName = qinyin.name,
          }
        end
      end
    else
      room:notifySkillInvoked(player, qinyin.name, "offensive", room:getOtherPlayers(player))
      player:broadcastSkillInvoke(qinyin.name, 1)
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if not p.dead then
          room:loseHp(p, 1, qinyin.name, player)
        end
      end
    end
  end,
})

return qinyin
