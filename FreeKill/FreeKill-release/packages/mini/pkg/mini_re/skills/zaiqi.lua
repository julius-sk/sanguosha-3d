local zaiqi = fk.CreateSkill {
  name = "mini_mou__zaiqi",
}

Fk:loadTranslationTable{
  ["mini_mou__zaiqi"] = "再起",
  [":mini_mou__zaiqi"] = "弃牌阶段结束时，你可以令至多X名角色依次选择一项（X为你本回合造成过的伤害值，且至多为3）：" ..
  "1.令你摸一张牌；2.弃置一张<font color='red'>♥</font>牌，然后你回复1点体力。",

  ["#mini_mou__zaiqi-choose"] = "再起：令至多%arg名角色选择：令你摸一张牌，或弃置一张<font color='red'>♥</font>牌、你回复1点体力",
  ["#mini_mou__zaiqi-give"] = "再起：弃置一张<font color='red'>♥</font>牌、%src回复1点体力，或点“取消”%src摸一张牌",

  ["$mini_mou__zaiqi1"] = "有夫人助阵，整军再战，何致不胜？",
  ["$mini_mou__zaiqi2"] = "她还在，我怎能倒下！",
}

zaiqi:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zaiqi.name) and player.phase == Player.Discard and
      #player.room.logic:getActualDamageEvents(1, function(e)
        local damage = e.data
        if damage.from == player then
          return true
        end
        return false
      end) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    player.room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      if damage.from == player then
        n = n + damage.damage
        return n >= 3
      end
      return false
    end)
    n = math.min(n, 3)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = room.alive_players,
      skill_name = zaiqi.name,
      prompt = "#mini_mou__zaiqi-choose:::"..n,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then return end
      if not p.dead then
        local draw = true
        if not p:isNude() then
          local cards = room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            pattern = ".|.|heart",
            skill_name = zaiqi.name,
            prompt = "#mini_mou__zaiqi-give:" .. player.id,
            cancelable = true,
          })
          if #cards > 0 then
            draw = false
            room:recover{
              who = player, num = 1, skillName = zaiqi.name,
            }
          end
        end
        if draw then
          player:drawCards(1, zaiqi.name)
        end
      end
    end
  end,
})

return zaiqi
