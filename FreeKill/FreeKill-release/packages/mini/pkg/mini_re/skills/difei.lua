
local difei = fk.CreateSkill {
  name = "mini__difei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__difei"] = "抵诽",
  [":mini__difei"] = "锁定技，每回合限一次，当你受到伤害后，你摸一张牌并弃置零至两张手牌，然后你展示所有手牌，若造成伤害的牌无花色或"..
  "你的手牌中没有与对你造成伤害的牌花色相同的牌，你回复1点体力。",

  ["#mini__difei-discard1"] = "抵诽：弃置至多两张手牌，然后展示手牌并回复1点体力",
  ["#mini__difei-discard2"] = "抵诽：弃置至多两张手牌，然后展示手牌，若其中没有%arg牌则回复1点体力",

  ["$mini__difei1"] = "吾心坦荡，真相自会大白。",
  ["$mini__difei2"] = "此事皆起孙氏，我又何必自扰。",
}

difei:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(difei.name) and
      player:usedSkillTimes(difei.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, difei.name)
    if player.dead then return end
    if not player:isKongcheng() then
      local prompt = "#mini__difei-discard1"
      if data.card and data.card.suit ~= Card.NoSuit then
        prompt = "#mini__difei-discard2:::" .. data.card:getSuitString(true)
      end
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 2,
        include_equip = false,
        skill_name = difei.name,
        cancelable = true,
        prompt = prompt,
      })
      if player.dead then return end
    end
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    if data.card == nil or
      data.card.suit == Card.NoSuit or
      not table.find(player:getCardIds("h"), function (id)
        return data.card:compareSuitWith(Fk:getCardById(id))
      end) then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = difei.name,
      }
    end
  end,
})

return difei
