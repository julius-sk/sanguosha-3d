local qiangxi = fk.CreateSkill({
  name = "ofl_ex__qiangxi",
})

Fk:loadTranslationTable{
  ["ofl_ex__qiangxi"] = "强袭",
  [":ofl_ex__qiangxi"] = "出牌阶段，你可以与一名本回合未选择过的角色拼点：若你赢，你摸一张牌或弃置其一张牌；"..
  "本回合第二次没赢时，你失去1点体力，对这两次拼点目标及其之间的所有其他角色各造成1点伤害，然后此技能本回合失效。",

  ["#ofl_ex__qiangxi"] = "强袭：与一名角色拼点，若赢，你摸一张牌或弃置其一张牌，若第二次没赢则造成伤害",
  ["ofl_ex__qiangxi_discard"] = "弃置%dest一张牌",
}

qiangxi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_ex__qiangxi",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select) and
      not table.contains(player:getTableMark("ofl_ex__qiangxi-turn"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "ofl_ex__qiangxi-turn", target)
    local pindian = player:pindian({ target }, qiangxi.name)
    if pindian.results[target].winner == player then
      if player.dead then return end
      local choices = { "draw1" }
      if not target:isNude() then
        table.insert(choices, "ofl_ex__qiangxi_discard::"..target.id)
      end
      local choice = room:askToChoice(player, {
        skill_name = qiangxi.name,
        choices = choices,
      })
      if choice == "draw1" then
        player:drawCards(1, qiangxi.name)
      else
        local card = room:askToChooseCard(player, {
          target = target,
          flag = "he",
          skill_name = qiangxi.name,
        })
        room:throwCard(card, qiangxi.name, target, player)
      end
    else
      local target2
      if #room.logic:getEventsOfScope(GameEvent.Pindian, 2, function(e)
        local dat = e.data
        if dat.from == player and dat.reason == qiangxi.name then
          for _, result in pairs(dat.results) do
            if result.winner ~= player then
              if target2 == nil then
                for p, _ in pairs(dat.results) do
                  target2 = p
                  break
                end
              end
              return true
            end
          end
        end
      end, Player.HistoryTurn) == 2 then
        room:loseHp(player, 1, qiangxi.name, player)
        local targets = {}
        local tmp = player.next
        local yes = false
        while tmp ~= player do
          if tmp == target or tmp == target2 then
            yes = true
          end
          if yes then
            table.insert(targets, tmp)
            if table.contains(targets, target) and table.contains(targets, target2) then
              break
            end
          end
          tmp = tmp.next
        end
        for _, p in ipairs(room:getOtherPlayers(player)) do
          if table.contains(targets, p) and not p.dead then
            room:damage{
              from = player,
              to = p,
              damage = 1,
              skillName = qiangxi.name,
            }
          end
        end
        room:invalidateSkill(player, qiangxi.name, "-turn")
      end
    end
  end,
})

return qiangxi
