
local zhengrong = fk.CreateSkill {
  name = "ty_m__zhengrong",
  derived_piles = "$guanqiujian__glory",
}

Fk:loadTranslationTable{
  ["ty_m__zhengrong"] = "征荣",
  [":ty_m__zhengrong"] = "当你造成或受到伤害后，你可以将受伤角色或伤害来源一张牌置于你的武将牌上，称为“荣”。",

  ["$ty_m__zhengrong1"] = "东征高句丽，保辽东安稳。",
  ["$ty_m__zhengrong2"] = "跨海东征，家国俱荣。",
}

zhengrong:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhengrong.name) and
      not data.to:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhengrong.name,
      prompt = "#zhengrong-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = zhengrong.name,
    })
    player:addToPile("$guanqiujian__glory", card, false, zhengrong.name)
  end,
})

zhengrong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhengrong.name) and
      data.from and not data.from:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhengrong.name,
      prompt = "#zhengrong-invoke::"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.from,
      flag = "he",
      skill_name = zhengrong.name,
    })
    player:addToPile("$guanqiujian__glory", card, false, zhengrong.name)
  end,
})

local AI = Fk.Ltk.AI
zhengrong:addAI(AI.reuse("zhengrong", AI.InvokeStrategy))

return zhengrong
