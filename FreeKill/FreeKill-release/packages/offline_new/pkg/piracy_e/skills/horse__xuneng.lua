local xuneng = fk.CreateSkill {
  name = "horse__xuneng",
}

Fk:loadTranslationTable{
  ["horse__xuneng"] = "蓄能",
  [":horse__xuneng"] = "出牌阶段，你可以消耗1点速度，令你本阶段使用的下一张单目标牌数值+X（X为你已损失体力值）。",

  ["#horse__xuneng"] = "蓄能：消耗1点速度，本阶段下一张单目标牌数值增加",
  ["@@horse__xuneng-phase"] = "蓄能",
}

xuneng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#horse__xuneng",
  can_use = function (self, player)
    return player:getMark("@ofl_speed") > 0
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@ofl_speed", 1)
    room:setPlayerMark(player, "@@horse__xuneng-phase", 1)
  end
})

xuneng:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@horse__xuneng-phase") > 0 and not data.card.multiple_targets
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@horse__xuneng-phase", 0)
    if player:isWounded() then
      if data.card.is_damage_card then
        data.additionalDamage = (data.additionalDamage or 0) + player:getLostHp()
      elseif data.card.name == "peach" then
        data.additionalRecover = (data.additionalRecover or 0) + player:getLostHp()
      elseif data.card.name == "analeptic" then
        if data.extra_data and data.extra_data.analepticRecover then
          data.additionalRecover = (data.additionalRecover or 0) + player:getLostHp()
        else
          data.extra_data = data.extra_data or {}
          data.extra_data.additionalDrank = (data.extra_data.additionalDrank or 0) + player:getLostHp()
        end
      else
        data.additionalEffect = (data.additionalEffect or 0) + player:getLostHp()
      end
    end
  end,
})

return xuneng
