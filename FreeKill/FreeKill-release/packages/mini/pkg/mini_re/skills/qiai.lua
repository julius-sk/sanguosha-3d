local qiai = fk.CreateSkill {
  name = "mini__qiai",
}

Fk:loadTranslationTable{
  ["mini__qiai"] = "七哀",
  [":mini__qiai"] = "出牌阶段，你可以令一名角色观看牌堆顶或你手牌中随机的两张牌并选择其中一张牌获得之。"..
  "若本回合选择过该类型的牌，你令其回复1点体力并摸一张牌，然后此技能本回合失效。",

  ["#mini__qiai"] = "七哀：令一名角色观看牌堆顶或你手牌中随机的两张牌，并选择其中一张牌获得之",
  ["#mini__qiai-get"] = "七哀：获得其中一张牌",
  ["@mini__qiai-turn"] = "七哀",

  ["$mini__qiai1"] = "蟋蟀夹岸鸣，孤鸟翩翩飞。",
  ["$mini__qiai2"] = "征夫心多怀，恻怆令吾悲。",
}

qiai:addEffect("active", {
  anim_type = "support",
  prompt = "#mini__qiai",
  interaction = function (self, player)
    local choices = { "Top", "hand_card" }
    if player:isKongcheng() then table.remove(choices) end -- 未验证过
    return UI.ComboBox{ choices = choices }
  end,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice = self.interaction.data
    local card = room:askToChooseCards(target, {
      target = player,
      min = 1,
      max = 1,
      flag = { card_data = { choice == "Top" and
        { "Top", room:getNCards(2) } or
        { player:toLogString(), room:tableRandomPick(player:getCardIds("h"), 2) }
      } },
      skill_name = qiai.name,
      prompt = "#mini__qiai-get",
      cancelable = false,
    })
    local cardType = Fk:getCardById(card[1]):getTypeString()
    room:obtainCard(target, card, false, fk.ReasonPrey, player, qiai.name)
    if not room:addTableMarkIfNeed(player, "@mini__qiai-turn", cardType .. "_char") and target:isAlive() then
      if target:isWounded() then
        room:recover{
          who = target,
          num = 1,
          skillName = qiai.name,
          recoverBy = player,
        }
      end
      if target:isAlive() then
        target:drawCards(1, qiai.name)
      end
      room:invalidateSkill(player, qiai.name, "-turn")
    end
  end,
})

return qiai
