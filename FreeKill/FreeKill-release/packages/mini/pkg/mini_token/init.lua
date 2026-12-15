-- SPDX-License-Identifier: GPL-3.0-or-later

local extension = Package:new("mini_token", Package.CardPack)
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_token/skills")

Fk:loadTranslationTable{
  ["mini_token"] = "小程序衍生牌",
}

local aurora_sword = fk.CreateCard{
  name = "&aurora_sword",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#aurora_sword_skill",
}
extension:addCardSpec("aurora_sword", Card.Diamond, 11)
Fk:loadTranslationTable{
  ["aurora_sword"] = "极光剑",
  [":aurora_sword"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>" ..
  "<b>武器技能</b>：当你使用【杀】指定一名角色为目标后，你可以弃置其一张牌，然后你摸一张牌。",

  ["#aurora_sword_skill"] = "极光剑",
  ["#aurora_sword-invoke"] = "极光剑：你可以弃置 %dest 一张牌，你摸一张牌",
}

local aurora_shield = fk.CreateCard{
  name = "&aurora_shield",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
  equip_skill = "#aurora_shield_skill",
}
extension:addCardSpec("aurora_shield", Card.Diamond, 12)
Fk:loadTranslationTable{
  ["aurora_shield"] = "极光盾",
  [":aurora_shield"] = "装备牌·防具<br/>"..
  "<b>防具技能</b>：当你成为【杀】的目标后，你可以摸一张牌，然后弃置当前回合角色一张牌。",

  ["#aurora_shield_skill"] = "极光盾",
  ["#aurora_shield-invoke"] = "极光盾：你可以摸一张牌，弃置当前回合角色一张牌",
}

local emperor_halberd = fk.CreateCard{
  name = "&emperor_halberd",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 4,
  equip_skill = "#emperor_halberd_skill",
  on_install = function(self, room, player)
    Weapon.onInstall(self, room, player)
    if player:getMark("mini__xiangmo") == 0 then
      room:setPlayerMark(player, "mini__xiangmo", 1)
      room:handleAddLoseSkills(player, "mini__xiangmo")
    end
  end,
}
extension:addCardSpec("emperor_halberd", Card.Diamond, 13)
Fk:loadTranslationTable{
  ["emperor_halberd"] = "帝皇战戟",
  [":emperor_halberd"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：4<br/>" ..
  "<b>武器技能</b>：锁定技，你使用本轮〖天行〗选择花色的牌无次数限制，其他角色使用此花色的牌不能指定你为目标。",

  ["#emperor_halberd_skill"] = "帝皇战戟",
}

local fire_dart = fk.CreateCard{
  name = "&fire_dart",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#fire_dart_skill",
}
extension:addCardSpec("fire_dart", Card.Heart, 5)
Fk:loadTranslationTable{
  ["fire_dart"] = "烈焰镖",
  [":fire_dart"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>" ..
  "<b>武器技能</b>：当你使用【杀】被抵消后，你可以对攻击范围内的一名角色造成1点火焰伤害。",

  ["#fire_dart_skill"] = "烈焰镖",
  ["#fire_dart-choose"] = "烈焰镖：你可以对攻击范围内的一名角色造成1点火焰伤害",
}

local fire_blade = fk.CreateCard{
  name = "&fire_blade",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 3,
  equip_skill = "#fire_blade_skill",
}
extension:addCardSpec("fire_blade", Card.Heart, 10)
Fk:loadTranslationTable{
  ["fire_blade"] = "烈焰刀",
  [":fire_blade"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：3<br/>" ..
  "<b>武器技能</b>：当你使用【杀】指定一名角色为目标后，你可以对其造成1点火焰伤害。",

  ["#fire_blade_skill"] = "烈焰刀",
  ["#fire_blade-invoke"] = "烈焰刀：你可以对 %dest 造成1点火焰伤害",
}

local fire_bow = fk.CreateCard{
  name = "&fire_bow",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 5,
  equip_skill = "#fire_bow_skill",
}
extension:addCardSpec("fire_bow", Card.Heart, 13)
Fk:loadTranslationTable{
  ["fire_bow"] = "烈焰弓",
  [":fire_bow"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：5<br/>" ..
  "<b>武器技能</b>：当你使用牌造成伤害后，你可以获得一张非伤害锦囊牌。",

  ["#fire_bow_skill"] = "烈焰弓",
  ["#fire_bow-invoke"] = "烈焰弓：你可以获得一张非伤害锦囊牌",
}

extension:loadCardSkels {
  aurora_sword,
  emperor_halberd,
  aurora_shield,
  fire_dart,
  fire_blade,
  fire_bow,
}

return extension
