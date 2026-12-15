local quanji = fk.CreateSkill {
  name = "ofl_wenxin__quanji",
}

Fk:loadTranslationTable{
  ["ofl_wenxin__quanji"] = "权计",
  [":ofl_wenxin__quanji"] = "其他角色回合开始时，你可以与其拼点，若你赢，该角色跳过准备阶段和判定阶段。",

  ["#ofl_wenxin__quanji-invoke"] = "权计：你可以与 %dest 拼点，若赢则其跳过准备阶段和判定阶段",
}

quanji:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(quanji.name) and
      not target.dead and player:canPindian(target)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = quanji.name,
      prompt = "#ofl_wenxin__quanji-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pindian = player:pindian({ target }, quanji.name)
    if target.dead then return end
    if pindian.results[target].winner == player then
      target:skip(Player.Start)
      target:skip(Player.Judge)
    end
  end,
})

return quanji
