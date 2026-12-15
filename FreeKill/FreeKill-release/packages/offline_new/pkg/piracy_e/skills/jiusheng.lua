
local jiusheng = fk.CreateSkill{
  name = "ofl__jiusheng",
}

Fk:loadTranslationTable{
  ["ofl__jiusheng"] = "九牲",
  [":ofl__jiusheng"] = "出牌阶段限一次，你可以选择任意名其他角色，你摸这些角色数的牌，令这些角色视为对你使用一张无距离限制的【杀】，"..
  "然后你弃置其中任意名角色各一张牌，此技能失效直到所有角色共失去了9点体力。",

  ["#ofl__jiusheng"] = "九牲：选择任意名其他角色，你摸这些角色数张牌，这些角色依次视为对你使用【杀】",
  ["#ofl__jiusheng-choose"] = "九牲：你可以弃置其中任意名角色各一张牌",
  ["@ofl__jiusheng"] = "九牲",
}

jiusheng:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__jiusheng",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(jiusheng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "@ofl__jiusheng", 9)
    room:sortByAction(effect.tos)
    player:drawCards(#effect.tos, jiusheng.name)
    for _, p in ipairs(effect.tos) do
      if player.dead then return end
      if not p.dead then
        room:useVirtualCard("slash", {}, p, player, jiusheng.name, true)
      end
    end
    if player.dead then return end
    local targets = table.filter(effect.tos, function (p)
      return not p:isNude()
    end)
    if #targets > 0 then
      targets = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 10,
        prompt = "#ofl__jiusheng-choose",
        skill_name = jiusheng.name,
        cancelable = true,
      })
      if #targets > 0 then
        for _, p in ipairs(targets) do
          if not p.dead and not p:isNude() then
            local card = room:askToChooseCard(player, {
              target = p,
              flag = "he",
              skill_name = jiusheng.name
            })
            room:throwCard(card, jiusheng.name, p, player)
          end
          if player.dead then return end
        end
      end
    end
  end,
})

jiusheng:addEffect(fk.HpLost, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("@ofl__jiusheng") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:removePlayerMark(player, "@ofl__jiusheng", data.num)
  end,
})

jiusheng:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@ofl__jiusheng") > 0 and skill:getSkeleton().name == jiusheng.name
  end,
})

jiusheng:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl__jiusheng", 0)
end)

return jiusheng
