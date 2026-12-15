
local xuanliu = fk.CreateSkill {
  name = "xuanliu",
}

Fk:loadTranslationTable{
  ["xuanliu"] = "旋流",
  [":xuanliu"] = "出牌阶段限一次，你可以令一名角色摸一张牌并可以使用一张牌。"..
  "若其使用的牌与你此阶段使用过的牌牌名相同，其重复此流程，每回合每种牌名限因此重复一次。",

  ["#xuanliu"] = "旋流：选择一名角色，其摸一张牌并使用一张牌，若使用你本阶段使用过的牌则重复此流程",
  ["#xuanliu-use"] = "旋流：你可以使用一张牌，若使用 %src 本阶段使用过的牌则重复此流程",

  ["$xuanliu1"] = "辟之贤才，其涌如通流大川，当趋源头活水。",
  ["$xuanliu2"] = "玄岂以一己之私，而误忠良！",
}

xuanliu:addEffect("active", {
  anim_type = "support",
  prompt = "#xuanliu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xuanliu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    while not target.dead do
      target:drawCards(1, xuanliu.name)
      if target.dead then return end
      local use = room:askToPlayCard(target, {
        skill_name = xuanliu.name,
        prompt = "#xuanliu-use:"..player.id,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if use == nil then return end
      if #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local u = e.data
        if u.from == player and u.card.trueName == use.card.trueName and
          not table.contains(room:getBanner("xuanliu-turn") or {}, use.card.trueName) then
          return true
        end
      end, Player.HistoryPhase) > 0 then
        local banner = room:getBanner("xuanliu-turn") or {}
        table.insert(banner, use.card.trueName)
        room:setBanner("xuanliu-turn", banner)
      else
        break
      end
    end
  end,
})

return xuanliu
