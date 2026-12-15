local shengyan = fk.CreateSkill {
  name = "mhsj__shengyan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mhsj__shengyan"] = "圣焰",
  [":mhsj__shengyan"] = "锁定技，你使用牌额外结算一次，然后你消耗1点魔力或失去1点体力，对一名其他角色造成1点火焰伤害。",

  ["#mhsj__shengyan-choose"] = "圣焰：对一名其他角色造成1点火焰伤害",
  ["loseMhsjMagic"] = "消耗魔力",
}

local U = require "packages.offline_new.ofl_util"

shengyan:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shengyan.name)
  end,
  on_use = function(self, event, target, player, data)
    data.additionalEffect = (data.additionalEffect or 0) + 1
    data.extra_data = data.extra_data or {}
    data.extra_data.mhsj__shengyan = player
  end,
})

shengyan:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      data.extra_data and data.extra_data.mhsj__shengyan == player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "loseHp" }
    if player:getMark("@!mhsj_energy") > 0 then
      table.insert(choices, "loseMhsjMagic")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = shengyan.name,
    })
    if choice == "loseHp" then
      room:loseHp(player, 1, shengyan.name, player)
    else
      U.costEnergy(player, 1, "mhsj")
    end
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mhsj__shengyan-choose",
      skill_name = shengyan.name,
      cancelable = false,
    })
    room:damage{
      from = player,
      to = to[1],
      damage = 1,
      damageType = fk.FireDamage,
      skillName = shengyan.name,
    }
  end,
})

return shengyan
