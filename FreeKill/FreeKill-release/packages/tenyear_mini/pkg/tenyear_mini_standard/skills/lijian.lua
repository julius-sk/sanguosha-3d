
local lijian = fk.CreateSkill {
  name = "ty_m__lijian",
}

Fk:loadTranslationTable{
  ["ty_m__lijian"] = "离间",
  [":ty_m__lijian"] = "出牌阶段限一次，你可以弃置一张牌并选择两名男性角色，令其中一名角色视为对另一名角色使用一张【决斗】。"..
  "若有角色因此受伤，你可以获得其一张牌。",

  ["#ty_m__lijian"] = "离间：弃置一张牌并选择两名其他男性角色，后选择的角色视为对先选择的角色使用一张【决斗】",
  ["#ty_m__lijian-prey"] = "离间：你可以获得 %dest 一张牌",

  ["$ty_m__lijian1"] = "",
  ["$ty_m__lijian2"] = "",
}

lijian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty_m__lijian",
  max_phase_use_time = 1,
  card_num = 1,
  target_num = 2,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    if #selected < 2 and to_select ~= player and to_select:isMale() then
      if #selected == 0 then
        return true
      else
        return to_select:canUseTo(Fk:cloneCard("duel"), selected[1])
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, lijian.name, player, player)
    if not effect.tos[1].dead and not effect.tos[2].dead then
      local use = room:useVirtualCard("duel", {}, effect.tos[2], effect.tos[1], lijian.name)
      if use and use.damageDealt and not player.dead then
        local to
        if use.damageDealt[effect.tos[2]] then
          to = effect.tos[2]
        elseif use.damageDealt[effect.tos[1]] then
          to = effect.tos[1]
        end
        if to and not to:isNude() and
          room:askToSkillInvoke(player, {
            skill_name = lijian.name,
            prompt = "#ty_m__lijian-prey::"..to.id,
          }) then
            local card = room:askToChooseCard(player, {
              target = to,
              flag = "he",
              skill_name = lijian.name,
            })
            room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, lijian.name, nil, false, player)
        end
      end
    end
  end,
  target_tip = function(self, _, to_select, selected, _, _, selectable, _)
    if not selectable then return end
    if #selected == 0 or (#selected > 0 and selected[1] == to_select) then
      return "lijian_tip_1"
    else
      return "lijian_tip_2"
    end
  end,
})

return lijian
