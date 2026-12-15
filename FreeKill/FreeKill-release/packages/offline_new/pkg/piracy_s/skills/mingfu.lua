
local mingfu = fk.CreateSkill {
  name = "ofl_evil__mingfu",
}

Fk:loadTranslationTable{
  ["ofl_evil__mingfu"] = "冥抚",
  [":ofl_evil__mingfu"] = "出牌阶段限一次，你可以选择两名手牌数不同的角色，其中手牌数较多的角色将一张手牌交给另一名角色，"..
  "然后你摸一张牌或回复1点体力。",

  ["#ofl_evil__mingfu"] = "冥抚：选择两名手牌数不同的角色，手牌多的角色交给对方一张手牌，你摸一张牌或回复1点体力",
  ["#ofl_evil__mingfu-give"] = "冥抚：请交给 %dest 一张手牌",
}

mingfu:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_evil__mingfu",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(mingfu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      return to_select:getHandcardNum() ~= selected[1]:getHandcardNum()
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local from, to = effect.tos[1], effect.tos[2]
    if from:getHandcardNum() > to:getHandcardNum() then
      from, to = to, from
    end
    local card = room:askToCards(to, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = mingfu.name,
      cancelable = false,
      prompt = "#ofl_evil__mingfu-give::"..from.id,
    })
    room:obtainCard(from, card, true, fk.ReasonGive, to, mingfu.name)
    if not player.dead then
      if not player:isWounded() or
        room:askToChoice(player, {
          choices = {"draw1", "recover"},
          skill_name = mingfu.name,
        }) == "draw1" then
        player:drawCards(1, mingfu.name)
      else
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = mingfu.name,
        }
      end
    end
  end,
})

return mingfu