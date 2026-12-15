
local qinwang = fk.CreateSkill {
  name = "wzzz__qinwang",
}

Fk:loadTranslationTable{
  ["wzzz__qinwang"] = "勤王",
  [":wzzz__qinwang"] = "每回合限一次，当你需要打出【杀】时，你可以弃置一张牌，然后令其他角色依次选择是否打出【杀】（视为由你打出），"..
  "响应的角色摸一张牌。",

  ["#wzzz__qinwang"] = "勤王：你可以弃置一张牌，令其他角色代替你打出一张【杀】并摸一张牌",
  ["#wzzz__qinwang-ask"] = "勤王：你可以替 %src 打出一张【杀】，摸一张牌",

  ["$wzzz__qinwang1"] = "大厦倾危，谁堪栋梁！",
  ["$wzzz__qinwang2"] = "国有危难，哪位将军请战？",
}

qinwang:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "slash",
  prompt = "#wzzz__qinwang",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = qinwang.name
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:throwCard(use.card.fake_subcards, qinwang.name, player, player)
    for _, p in ipairs(room:getOtherPlayers(player)) do
      local respond = room:askToResponse(p, {
        skill_name = qinwang.name,
        pattern = "slash",
        prompt = "#wzzz__qinwang-ask:"..player.id,
        cancelable = true,
      })
      if respond then
        respond.skipDrop = true
        room:responseCard(respond)
        if not p.dead then
          p:drawCards(1, qinwang.name)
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
    return ""
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player, response)
    return response and not player:isNude() and player:usedSkillTimes(qinwang.name, Player.HistoryTurn) == 0
  end,
})

return qinwang
