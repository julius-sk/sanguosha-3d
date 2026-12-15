
local jiefan = fk.CreateSkill({
  name = "mini_mou__jiefan",
})

Fk:loadTranslationTable{
  ["mini_mou__jiefan"] = "解烦",
  [":mini_mou__jiefan"] = "出牌阶段限一次，你可以指定一名角色并选择一项："..
  "1.令攻击范围内含有其的角色依次弃置一张牌；2.其摸攻击范围内含有其的角色数张牌；背水：此技能失效直到你造成伤害。",

  ["#mini_mou__jiefan"] = "解烦：指定一名角色，选择令其摸牌或令攻击范围内有其的角色弃牌",
  ["mini_mou__jiefan_discard"] = "令攻击范围内含有其的角色弃牌",
  ["mini_mou__jiefan_draw"] = "令其摸牌",
  ["mini_mou__jiefan_beishui"] = "背水",

  ["$mini_mou__jiefan1"] = "叛贼扰国乱民，吾代主公平之。",
  ["$mini_mou__jiefan2"] = "亲率平叛，以解主公之患。",
}

jiefan:addEffect("active", {
  anim_type = "control",
  prompt = "#mini_mou__jiefan",
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox {
    options = {
      "mini_mou__jiefan_discard",
      "mini_mou__jiefan_draw",
      "mini_mou__jiefan_beishui",
    },
    direct_send = true,
  },
  can_use = function(self, player)
    return player:usedSkillTimes(jiefan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets == 1 then
      return { "mini_mou__jiefan_discard", "mini_mou__jiefan_draw", "mini_mou__jiefan_beishui" }
    end
    return {}
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice = self.interaction.data
    local targets = table.filter(room:getOtherPlayers(target), function (p)
      return p:inMyAttackRange(target)
    end)
    if choice == "mini_mou__jiefan_beishui" then
      room:invalidateSkill(player, jiefan.name, nil, jiefan.name)
    end
    if choice == "mini_mou__jiefan_beishui" or choice == "mini_mou__jiefan_discard" then
      for _, p in ipairs(targets) do
        if not p:isNude() then
          room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = jiefan.name,
            cancelable = false,
          })
        end
      end
    end
    if choice == "mini_mou__jiefan_beishui" or choice == "mini_mou__jiefan_draw" then
      if #targets > 0 and not target.dead then
        target:drawCards(#targets, jiefan.name)
      end
    end
  end,
})

jiefan:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      player:getTableMark(MarkEnum.InvalidSkills)[jiefan.name]
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:validateSkill(player, jiefan.name)
  end,
})

return jiefan
