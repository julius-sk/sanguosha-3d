local chaodao = fk.CreateSkill {
  name = "mrss__chaodao",
}

Fk:loadTranslationTable{
  ["mrss__chaodao"] = "超导",
  [":mrss__chaodao"] = "当未来战士使用一张牌时，你可以消耗1点能量，令此牌数值+1，直到此牌结算结束。",

  ["#mrss__chaodao-invoke"] = "超导：你可以消耗1点能量，令此%arg数值+1",
}

local U = require "packages.offline_new.ofl_util"

chaodao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(chaodao.name) and player:getMark("@!mrss_energy") > 0 and
      (target.general:startsWith("mrss2__") or target.deputyGeneral:startsWith("mrss2__"))
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = chaodao.name,
      prompt = "#mrss__chaodao-invoke:::"..data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } } )
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    U.costEnergy(player, 1, "mrss")
    data.extra_data = data.extra_data or {}
    data.extra_data.mrss__chaodao = (data.extra_data.mrss__chaodao or 0) + 1
    if data.card.is_damage_card then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif data.card.name == "peach" then
      data.additionalRecover = (data.additionalRecover or 0) + 1
    elseif data.card.name == "analeptic" then
      if data.extra_data and data.extra_data.analepticRecover then
        data.additionalRecover = (data.additionalRecover or 0) + 1
      else
        data.extra_data = data.extra_data or {}
        data.extra_data.additionalDrank = (data.extra_data.additionalDrank or 0) + 1
      end
    else
      data.additionalEffect = (data.additionalEffect or 0) + 1
    end
  end,
})

chaodao:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return target == player and (data.extra_data or {}).mrss__chaodao
  end,
  on_refresh = function (self, event, target, player, data)
    data:setResponseTimes(1 + data.extra_data.mrss__chaodao, data.to)
  end,
})

return chaodao
