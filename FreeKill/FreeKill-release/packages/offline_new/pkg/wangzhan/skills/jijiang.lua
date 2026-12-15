
local jijiang = fk.CreateSkill {
  name = "wzzz__jijiang",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable {
  ["wzzz__jijiang"] = "激将",
  [":wzzz__jijiang"] = "主公技，你可以令其他蜀势力角色在你需要使用或打出【杀】时，依次选择是否打出一张【杀】（视为由你使用或打出），"..
  "然后其可以令你摸一张牌（每回合限一次）。",

  ["#wzzz__jijiang"] = "激将：令其他蜀势力角色选择是否替你出【杀】",
  ["#wzzz__jijiang-invoke"] = "激将：是否令 %src 摸一张牌？",

  ["$wzzz__jijiang1"] = "此战，有将军在，方可胜。",
  ["$wzzz__jijiang2"] = "蜀汉霸业，方需将军出战。",
}

jijiang:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#wzzz__jijiang",
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = jijiang.name
    return c
  end,
  before_use = function(self, player, use)
    local room = player.room
    if #use.tos > 0 and not use.noIndicate then
      room:doIndicate(player, use.tos)
    end

    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p.kingdom == "shu" then
        local respond = room:askToResponse(p, {
          skill_name = jijiang.name,
          pattern = "slash",
          prompt = "#jijiang-ask:"..player.id,
          cancelable = true,
        })
        if respond then
          respond.skipDrop = true
          room:responseCard(respond)
          if player:getMark("wzzz__jijiang_draw-turn") == 0 and
            not player.dead and not p.dead and
            room:askToSkillInvoke(p, {
              skill_name = jijiang.name,
              prompt = "#wzzz__jijiang-invoke:"..player.id,
            }) then
            room:setPlayerMark(player, "wzzz__jijiang_draw-turn", 1)
            player:drawCards(1, jijiang.name)
          end
          if not respond.nullified then
            use.card = respond.card
            return
          else
            room:moveCards({
              ids = room:getSubcardsByRule(respond.card, { Card.Processing }),
              toArea = Card.DiscardPile,
              moveReason = fk.ReasonResponse,
            })
          end
        end
      end
    end

    room:setPlayerMark(player, "jijiang_failed-phase", 1)
    return jijiang.name
  end,
  enabled_at_play = function(self, player)
    return player:getMark("jijiang_failed-phase") == 0 and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p.kingdom == "shu" and p ~= player
      end)
  end,
  enabled_at_response = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p.kingdom == "shu" and p ~= player
    end)
  end,
})

return jijiang
