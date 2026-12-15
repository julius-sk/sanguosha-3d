-- 白衣渡江：使用者令目标将手牌摸至与手牌最多的角色相同，或弃置至与手牌最少的角色相同。
local skill = fk.CreateSkill {
  name = "crossing_the_river_in_white_skill",
}

Fk:loadTranslationTable{
  ["crossing_the_river_draw"] = "令其将手牌摸至全场最多",
  ["crossing_the_river_discard"] = "令其将手牌弃置至全场最少",
  ["#crossing_the_river-discard"] = "白衣渡江：弃置 %arg 张手牌",
}

skill:addEffect("cardskill", {
  prompt = "#crossing_the_river_in_white_skill",
  target_num = 1,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if to.dead then return end
    local max, min = 0, 999
    for _, p in ipairs(room.alive_players) do
      local n = p:getHandcardNum()
      if n > max then max = n end
      if n < min then min = n end
    end
    local choice = "crossing_the_river_draw"
    if not from.dead then
      choice = room:askToChoice(from, {
        choices = { "crossing_the_river_draw", "crossing_the_river_discard" },
        skill_name = skill.name,
      })
    end
    local n = to:getHandcardNum()
    if choice == "crossing_the_river_draw" then
      if max > n then
        to:drawCards(max - n, skill.name)
      end
    elseif n > min then
      room:askToDiscard(to, {
        min_num = n - min,
        max_num = n - min,
        include_equip = false,
        skill_name = skill.name,
        prompt = "#crossing_the_river-discard:::" .. (n - min),
        cancelable = false,
      })
    end
  end,
})

return skill
