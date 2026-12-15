local cipao = fk.CreateSkill {
  name = "mrss__cipao",
}

Fk:loadTranslationTable{
  ["mrss__cipao"] = "磁炮",
  [":mrss__cipao"] = "出牌阶段限一次，你可以消耗1点能量，对一名未来战士造成2点伤害。",

  ["#mrss__cipao"] = "磁炮：消耗1点能量，对一名未来战士造成2点伤害",
}

local U = require "packages.offline_new.ofl_util"

cipao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mrss__cipao",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(cipao.name, Player.HistoryPhase) == 0 and
      player:getMark("@!mrss_energy") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    return #selected == 0 and (to_select.general:startsWith("mrss2__") or to_select.deputyGeneral:startsWith("mrss2__"))
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    U.costEnergy(player, 1, "mrss")
      room:damage{
        from = player,
        to = effect.tos[1],
        damage = 2,
        skillName = cipao.name,
      }
  end
})

return cipao
