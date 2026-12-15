
local fanjian = fk.CreateSkill{
  name = "ty_m__fanjian",
}

Fk:loadTranslationTable{
  ["ty_m__fanjian"] = "反间",
  [":ty_m__fanjian"] = "出牌阶段限两次，你可以展示一张手牌并交给一名其他角色，其选择一项："..
  "1.展示所有手牌，弃置所有与此牌同颜色的牌；2.失去1点体力并随机弃置一张装备区里的牌。",

  ["#ty_m__fanjian"] = "反间：展示一张手牌并交给一名角色，令其选择一项",
  ["ty_m__fanjian_show"] = "展示手牌，弃置你所有的%arg牌",
  ["ty_m__fanjian_loseHp"] = "失去1点体力，随机弃置一张装备",

  ["$ty_m__fanjian1"] = "",
  ["$ty_m__fanjian2"] = "",
}

fanjian:addEffect("active", {
  anim_type = "control",
  card_num = 1,
  target_num = 1,
  prompt = "#ty_m__fanjian",
  can_use = function(self, player)
    return player:usedSkillTimes(fanjian.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cid = effect.cards[1]
    player:showCards(cid)
    if player.dead then return end
    local color = Fk:getCardById(cid):getColorString()
    room:obtainCard(target, cid, true, fk.ReasonGive, player, fanjian.name)
    if target.dead then return end
    local choice = room:askToChoice(target, {
      choices = { "ty_m__fanjian_show:::" .. color, "ty_m__fanjian_loseHp" },
      skill_name = fanjian.name,
    })
    if choice == "ty_m__fanjian_loseHp" then
      room:loseHp(target, 1, fanjian.name, player)
      if #target:getCardIds("e") > 0 then
        room:throwCard(room:tableRandomPick(target:getCardIds("e")), fanjian.name, target, target)
      end
    else
      local cards = target:getCardIds("h")
      target:showCards(cards)
      room:delay(500)
      if target.dead then return end
      local discards = table.filter(target:getCardIds("he"), function(id)
        return Fk:getCardById(id):getColorString() == color and not target:prohibitDiscard(id)
      end)
      if #discards > 0 then
        room:throwCard(discards, fanjian.name, target, target)
      end
    end
  end,
})

return fanjian
