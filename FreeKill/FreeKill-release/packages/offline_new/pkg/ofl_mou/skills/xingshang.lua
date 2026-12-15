local xingshang = fk.CreateSkill {
  name = "ofl_mou__xingshang",
}

Fk:loadTranslationTable{
  ["ofl_mou__xingshang"] = "行殇",
  [":ofl_mou__xingshang"] = "当一名角色受到伤害后（每回合限一次）或死亡时，则你获得2枚“颂”标记（至多9枚）。<br>" ..
  "出牌阶段限两次，你可以选择一名角色，移去任意数量的“颂”令其执行一次“祭奠”：<br>"..
  "2枚，复原武将牌，摸三张牌；<br>" ..
  "3枚，回复1点体力并加1点体力上限，恢复一个已废除的装备栏；<br>"..
  "4枚，若该角色为你，<a href='oflMemorialize'>追思</a>一名已死亡的角色。",

  ["#ofl_mou__xingshang"] = "行殇：选择一名角色，消耗对应的“颂”标记对其进行增益",
  ["@ofl_mou__xingshang_song"] = "颂",
  ["@ofl_mou__xingshang_memorialized"] = "行殇",
  ["ofl_mou__xingshang_draw"] = "2枚：复原武将牌，摸三张牌",
  ["ofl_mou__xingshang_recover"] = "3枚：恢复体力与区域",
  ["ofl_mou__xingshang_memorialize"] = "4枚：追思技能",
  ["#ofl_mou__xingshang-resume"] = "行殇：选择要恢复的装备栏",

  ["$ofl_mou__xingshang1"] = "众士出生入死，孤当敛而奠之。",
  ["$ofl_mou__xingshang2"] = "身既死兮神以灵，魂魄毅兮为鬼雄。",
}

xingshang:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl_mou__xingshang",
  card_num = 0,
  min_target_num = 0,
  max_target_num = 1,
  interaction = function(self, player)
    local all_choices = {
      "ofl_mou__xingshang_draw",
      "ofl_mou__xingshang_recover",
      "ofl_mou__xingshang_memorialize",
    }
    local choices = {}
    local n = player:getMark("@ofl_mou__xingshang_song")
    if n > 1 then
      table.insert(choices, all_choices[1])
      if n > 2 then
        table.insert(choices, all_choices[2])
      end
      if n > 3 and
        table.find(Fk:currentRoom().players, function(p)
          return p.dead and p.rest < 1 and not table.contains(Fk:currentRoom():getBanner("memorializedPlayers") or {}, p.id)
        end) then
        table.insert(choices, all_choices[3])
      end
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedEffectTimes(self.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) < 2 and player:getMark("@ofl_mou__xingshang_song") > 1
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if self.interaction.data == "ofl_mou__xingshang_memorialize" then
      return false
    else
      return #selected == 0
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data == "ofl_mou__xingshang_memorialize" then
      return #selected == 0
    else
      return #selected == 1
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]

    local choice = self.interaction.data
    if choice == "ofl_mou__xingshang_draw" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 2)
      target:reset()
      if not target.dead then
        target:drawCards(3, xingshang.name)
      end
    elseif choice == "ofl_mou__xingshang_recover" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 3)
      room:recover({
        who = target,
        num = 1,
        recoverBy = player,
        skillName = xingshang.name,
      })
      if target.dead then return end
      room:changeMaxHp(target, 1)
      if not target.dead and #target.sealedSlots > 0 then
        local slots = table.simpleClone(target.sealedSlots)
        table.removeOne(slots, Player.JudgeSlot)
        local slot = room:askToChoice(target, {
          choices = slots,
          skill_name = xingshang.name,
          prompt = "#ofl_mou__xingshang-resume",
        })
        room:resumePlayerArea(target, { slot })
      end
    elseif choice == "ofl_mou__xingshang_memorialize" then
      room:removePlayerMark(player, "@ofl_mou__xingshang_song", 4)

      local availablePlayers = table.map(table.filter(room.players, function(p)
        return not p:isAlive() and p.rest < 1 and not table.contains(room:getBanner("memorializedPlayers") or {}, p.id)
      end), Util.IdMapper)
      local toId
      local result = room:askToCustomDialog(player, {
        skill_name = xingshang.name,
        component = {
          url = "packages/mobile/qml/ZhuiSiBox.qml",
          prop = {
            allPlayerIds = availablePlayers,
            titleName = "$MouXingShang",
          },
        }
      })

      if result == "" then
        toId = room:tableRandomPick(availablePlayers)
      else
        toId = result.playerId
      end

      local to = room:getPlayerById(toId)
      local zhuisiPlayers = room:getBanner("memorializedPlayers") or {}
      table.insertIfNeed(zhuisiPlayers, to.id)
      room:setBanner("memorializedPlayers", zhuisiPlayers)
      local skills = Fk.generals[to.general]:getSkillNameList()
      if to.deputyGeneral ~= "" then
        table.insertTableIfNeed(skills, Fk.generals[to.deputyGeneral]:getSkillNameList())
      end
      skills = table.filter(skills, function(skill_name)
        local skill = Fk.skills[skill_name]
        local attachedKingdom = skill:getSkeleton().attached_kingdom or {}
        return not skill:hasTag(Skill.Lord) and not (#attachedKingdom > 0 and not table.contains(attachedKingdom, player.kingdom))
      end)
      if #skills > 0 then
        room:handleAddLoseSkills(player, table.concat(skills, "|"))
      end
      room:setPlayerMark(player, "@ofl_mou__xingshang_memorialized", to.deputyGeneral ~= "" and "seat#" .. to.seat or to.general)
      room:handleAddLoseSkills(player, "-ofl_mou__xingshang|-ofl_mou__fangzhu|-ofl_mou__songwei")
    end
  end,
})

xingshang:addEffect(fk.Damaged, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xingshang.name) and player:getMark("@ofl_mou__xingshang_song") < 9 and
      player:usedEffectTimes(self.name, Player.HistoryTurn) < 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl_mou__xingshang_song", math.min(2, 9 - player:getMark("@ofl_mou__xingshang_song")))
  end,
})

xingshang:addEffect(fk.Death, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xingshang.name) and player:getMark("@ofl_mou__xingshang_song") < 9
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl_mou__xingshang_song", math.min(2, 9 - player:getMark("@ofl_mou__xingshang_song")))
  end,
})

return xingshang
