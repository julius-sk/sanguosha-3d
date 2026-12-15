local fangming = fk.CreateSkill {
  name = "mini__fangming",
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "mini__fangming_update"
    end
  end,
}

Fk:loadTranslationTable{
  ["mini__fangming"] = "方命",
  [":mini__fangming"] = "出牌阶段，你可以令一名角色选择一项：1.将一张牌置于牌堆顶（不能放置本回合此技能已放置花色），然后你从牌堆底摸一张牌；"..
  "2.你对其造成1点伤害，然后此技能失效直到回合结束（修改后：本回合你不能再对其发动此技能）。",

  ["mini__fangming_update"] = "出牌阶段，你可以令一名角色选择一项：1.将一张牌置于牌堆顶（不能放置本回合此技能已放置花色），然后你从牌堆底摸一张牌；"..
  "2.你对其造成1点伤害，然后本回合你不能再对其发动此技能。",

  ["#mini__fangming"] = "方命：令一名角色选择将牌置于牌堆顶或你对其造成伤害",
  ["#mini__fangming-ask"] = "方命：将一张牌置于牌堆顶且 %src 从牌堆底摸一张牌，或点“取消”其对你造成1点伤害",

  ["$mini__fangming1"] = "",
  ["$mini__fangming2"] = "",
}

fangming:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini__fangming",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and not table.contains(player:getTableMark("mini__fangming-turn"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local suits = { "spade", "heart", "club", "diamond" }
    for _, suit in ipairs(player:getTableMark("mini__fangming_suits-turn")) do
      table.removeOne(suits, suit)
    end
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = fangming.name,
      cancelable = true,
      pattern = ".|.|"..table.concat(suits, ","),
      prompt = "#mini__fangming-ask:"..player.id,
    })
    if #card > 0 then
      room:addTableMarkIfNeed(player, "mini__fangming_suits-turn", Fk:getCardById(card[1]):getSuitString())
      room:moveCards({
        ids = card,
        from = target,
        toArea = Card.DrawPile,
        moveReason = fk.ReasonPut,
        skillName = fangming.name,
      })
      if not player.dead then
        player:drawCards(1, fangming.name, "bottom")
      end
    else
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = fangming.name,
      }
      if not player.dead then
        if player:getMark(fangming.name) == 0 then
          room:invalidateSkill(player, fangming.name, "-turn")
        else
          room:addTableMark(player, "mini__fangming-turn", target)
        end
      end
    end
  end,
})

return fangming
