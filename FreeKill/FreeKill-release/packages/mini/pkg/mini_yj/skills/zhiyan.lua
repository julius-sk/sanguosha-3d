
local zhiyan = fk.CreateSkill {
  name = "mini__zhiyan",
}

Fk:loadTranslationTable{
  ["mini__zhiyan"] = "直言",
  [":mini__zhiyan"] = "结束阶段，你可以令一名角色摸一张牌并展示之，若为：装备牌，该角色使用此牌并回复1点体力；非装备牌，你摸一张牌。",

  ["#mini__zhiyan-choose"] = "直言：令一名角色摸一张牌并展示，若为装备牌，其使用并回复1点体力，否则你摸一张牌",

  ["$mini__zhiyan1"] = "臣以为，此事断不可如此行之！",
  ["$mini__zhiyan2"] = "此语久积在心，不吐不快！",
}

zhiyan:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhiyan.name) and player.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = zhiyan.name,
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      prompt = "#mini__zhiyan-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = to:drawCards(1, zhiyan.name)
    if #cards == 0 then return end
    local id = cards[1]
    if not table.contains(to:getCardIds("h"), id) then return end
    to:showCards(id)
    room:delay(1000)
    local card = Fk:getCardById(id)
    if card.type == Card.TypeEquip then
      if table.contains(to:getCardIds("h"), id) and not to.dead and to:canUse(card) then
        if to:canUseTo(card, to) then
          room:useCard({
            from = to,
            tos = {to},
            card = card,
          })
        else
          room:askToUseRealCard(to, {
            pattern = {card.id},
            skill_name = zhiyan.name,
            prompt = "#zhiyan-use:::"..card:toLogString(),
            cancelable = false,
          })
        end
        if not to.dead then
          room:recover{
            who = to,
            num = 1,
            recoverBy = player,
            skillName = zhiyan.name,
          }
        end
      end
    elseif not player.dead then
      player:drawCards(1, zhiyan.name)
    end
  end,
})

zhiyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        local card = Fk:getCardById(Fk:currentRoom().draw_pile[1] or 1)
        logic:drawCards(p, 1)
        if card.type == Card.TypeEquip then
          logic:useCard{
            from = p,
            tos = { p },
            card = card,
          }
          logic:recover{
            who = p,
            num = 1,
            recoverBy = ai.player,
          }
        else
          logic:drawCards(ai.player, 1)
        end
      end,
    })
  end,
})

return zhiyan
