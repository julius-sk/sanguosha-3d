
local dingpan = fk.CreateSkill{
  name = "ty_m__dingpan",
}

Fk:loadTranslationTable{
  ["ty_m__dingpan"] = "定叛",
  [":ty_m__dingpan"] = "出牌阶段限X次（X为存活角色数且至多为五），你可以令一名装备区里有牌的角色摸一张牌，然后其选择一项："..
  "1.令你弃置其装备区里的一张牌；2.获得其装备区里的所有牌，若如此做，你对其造成1点伤害。",

  ["$ty_m__dingpan1"] = "从孙者生，从刘者死！",
  ["$ty_m__dingpan2"] = "多行不义必自毙！",
}

dingpan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#dingpan",
  card_num = 0,
  target_num = 1,
  times = function(self, player)
    return player.phase == Player.Play and
    math.min(#Fk:currentRoom().alive_players, 5) - player:usedSkillTimes(dingpan.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(dingpan.name, Player.HistoryPhase) < math.min(#Fk:currentRoom().alive_players, 5)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and #to_select:getCardIds("e") > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    target:drawCards(1, dingpan.name)
    if target.dead then return end
    local choices = { "dingpan_damage:"..player.id }
    if #target:getCardIds("e") > 0 and not player.dead then
      table.insert(choices, 1, "dingpan_discard:"..player.id)
    end
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = dingpan.name,
    })
    if choice:startsWith("dingpan_discard") then
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "e",
        skill_name = dingpan.name,
      })
      room:throwCard(id, dingpan.name, target, player)
    else
      room:moveCardTo(target:getCardIds("e"), Card.PlayerHand, target, fk.ReasonJustMove, dingpan.name, nil, true, target)
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          skillName = dingpan.name,
        }
      end
    end
  end,
})

return dingpan
