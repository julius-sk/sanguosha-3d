local jiyan = fk.CreateSkill {
  name = "mrss__jiyan",
}

Fk:loadTranslationTable{
  ["mrss__jiyan"] = "极湮",
  [":mrss__jiyan"] = "出牌阶段限一次，你可以消耗任意点能量并选择一项：1.获得等量的护甲；"..
  "2.对你攻击范围内的等量名其他角色各造成1点雷电伤害。",

  ["mrss__jiyan_shield"] = "获得护甲",
  ["mrss__jiyan_damage"] = "造成雷电伤害",
  ["#mrss__jiyan_shield"] = "极湮：消耗任意点能量，获得等量的护甲",
  ["#mrss__jiyan_damage"] = "极湮：消耗任意点能量，对攻击范围内等量角色各造成1点雷电伤害",
}

local U = require "packages.offline_new.ofl_util"

jiyan:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self, player)
    return "#"..self.interaction.data
  end,
  max_phase_use_time = 1,
  interaction = UI.ComboBox { choices = { "mrss__jiyan_shield", "mrss__jiyan_damage" } },
  card_num = 0,
  min_target_num = 0,
  can_use = function (self, player)
    return player:usedSkillTimes(jiyan.name, Player.HistoryPhase) == 0 and
      player:getMark("@!mrss_energy") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "mrss__jiyan_shield" then
      return false
    else
      return #selected < player:getMark("@!mrss_energy") and player:inMyAttackRange(to_select)
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data == "mrss__jiyan_shield" then
      return #selected == 0
    else
      return #selected > 0
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if self.interaction.data == "mrss__jiyan_shield" then
      local num = room:askToNumber(player, {
        skill_name = jiyan.name,
        min = 1,
        max = player:getMark("@!mrss_energy"),
        cancelable = false,
        prompt = "#mrss__jiyan_shield",
      })
      U.costEnergy(player, num, "mrss")
      room:changeShield(player, num)
      if player:hasSkill("mrss__chaopin") and player.shield >= player.hp and player:getMark("@@mrss__chaopin") == 0 and
        room:askToSkillInvoke(player, {
          skill_name = "mrss__chaopin",
          prompt = "#mrss__chaopin-invoke",
        }) then
        room:setPlayerMark(player, "@!mrss_energy", 5)
        room:setPlayerMark(player, "@@mrss__chaopin", 1)
      end
    else
      U.costEnergy(player, #effect.tos, "mrss")
      room:sortByAction(effect.tos)
      for _, p in ipairs(effect.tos) do
        if not p.dead then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            skillName = jiyan.name,
            damageType = fk.ThunderDamage,
          }
        end
      end
    end
  end
})

return jiyan
