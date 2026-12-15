-- SPDX-License-Identifier: GPL-3.0-or-later

local extension = Package:new("ofl_token", Package.CardPack)
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/ofl_token/skills")

Fk:loadTranslationTable{
  ["ofl_token"] = "线下衍生牌",
}

local shzj__burning_camps = fk.CreateCard{
  name = "&shzj__burning_camps",
  type = Card.TypeTrick,
  skill = "shzj__burning_camps_skill",
  is_damage_card = true,
  damage_type = fk.FireDamage,
}
extension:addCardSpec("shzj__burning_camps", Card.Heart, 3)
Fk:loadTranslationTable{
  ["shzj__burning_camps"] = "火烧连营",
  [":shzj__burning_camps"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名有牌的角色<br/>"..
  "<b>效果</b>：你展示目标角色的一张牌，然后你可以弃置一张与展示牌花色相同的手牌，若如此做，你弃置展示的牌并对其造成1点火焰伤害。"..
  "若其受到伤害前处于横置状态，此牌结算后，你获得此【火烧连营】。",

  ["shzj__burning_camps_skill"] = "火烧连营",
  ["#shzj__burning_camps_skill"] = "展示一名角色的一张牌，然后可以弃置一张花色相同的手牌对其造成1点火焰伤害并弃置其展示牌",
}

local destroy_indiscrimintely = fk.CreateCard{
  name = "&destroy_indiscrimintely",
  type = Card.TypeTrick,
  skill = "destroy_indiscrimintely_skill",
  is_damage_card = true,
}
extension:addCardSpec("destroy_indiscrimintely", Card.Heart, 4)
Fk:loadTranslationTable{
  ["destroy_indiscrimintely"] = "玉石皆碎",
  [":destroy_indiscrimintely"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：你对目标角色造成1点伤害，然后你失去1点体力。",

  ["destroy_indiscrimintely_skill"] = "玉石皆碎",
  ["#destroy_indiscrimintely_skill"] = "对一名角色造成1点伤害，你失去1点体力",
}

local cure_poison_with_poison = fk.CreateCard{
  name = "&cure_poison_with_poison",
  type = Card.TypeTrick,
  skill = "cure_poison_with_poison_skill",
  is_damage_card = true,
}
extension:addCardSpec("cure_poison_with_poison", Card.Heart, 5)
Fk:loadTranslationTable{
  ["cure_poison_with_poison"] = "以毒攻毒",
  [":cure_poison_with_poison"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名已受伤的角色<br/>"..
  "<b>效果</b>：你观看目标角色的所有手牌，若你与其手牌中均有【毒】，你弃置其中一张并与其各摸两张牌；否则，你与其各受到1点无来源伤害。",

  ["cure_poison_with_poison_skill"] = "以毒攻毒",
  ["#cure_poison_with_poison_skill"] = "选择一名已受伤角色观看其手牌，若你与其手牌中均有【毒】，弃置其中一张并与其各摸两张牌，否则各受到1点伤害",
}

local soul_return = fk.CreateCard{
  name = "&soul_return",
  type = Card.TypeTrick,
  skill = "soul_return_skill",
}
extension:addCardSpec("soul_return")
Fk:loadTranslationTable{
  ["soul_return"] = "回魂",
  [":soul_return"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：若目标角色因〖忘魂〗失去过技能，其获得此技能。此牌因使用进入弃牌堆后，销毁此牌。",

  ["soul_return_skill"] = "回魂",
  ["#soul_return_skill"] = "令一名角色获得因“忘魂”失去过的技能",
}

local shzj__dragon_phoenix = fk.CreateCard{
  name = "&shzj__dragon_phoenix",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#shzj__dragon_phoenix_skill",
  on_uninstall = function(self, room, player)
    Weapon.onUninstall(self, room, player)
    player:setSkillUseHistory("#shzj__dragon_phoenix_skill", 0, Player.HistoryTurn)
  end,
}
extension:addCardSpec("shzj__dragon_phoenix", Card.Spade, 2)
Fk:loadTranslationTable{
  ["shzj__dragon_phoenix"] = "飞龙夺凤",
  [":shzj__dragon_phoenix"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：每回合限一次，当你使用【杀】指定一个目标后，你可以摸一张牌或令其弃置一张牌。",
}

local imperial_sword = fk.CreateCard{
  name = "&imperial_sword",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#imperial_sword_skill",
}
extension:addCardSpec("imperial_sword", Card.Spade, 5)
Fk:loadTranslationTable{
  ["imperial_sword"] = "尚方宝剑",
  [":imperial_sword"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：当装备区内的此牌被弃置时，防止之。与你势力相同的角色使用【杀】指定目标后，你可以交给其一张手牌或获得其一张手牌。",
}

local iron_bud = fk.CreateCard{
  name = "&iron_bud",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  dynamic_attack_range = function(self, player)
    if player then
      local mark = player:getMark("iron_bud-turn")
      return mark > 0 and mark or 2
    end
    return 2
  end,
  equip_skill = "#iron_bud_skill",
  on_uninstall = function(self, room, player)
    Weapon.onUninstall(self, room, player)
    room:setPlayerMark(player, "iron_bud-turn", 0)
  end,
}
extension:addCardSpec("iron_bud", Card.Spade, 5)
Fk:loadTranslationTable{
  ["iron_bud"] = "铁蒺藜骨朵",
  [":iron_bud"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：准备阶段，你可以将此牌的攻击范围改为X直到回合结束或此牌离开装备区（X为你的体力值）。",
}

local xuanhua_axe = fk.CreateCard{
  name = "&xuanhua_axe",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 3,
  equip_skill = "#xuanhua_axe_skill",
}
extension:addCardSpec("xuanhua_axe", Card.Diamond, 5)
Fk:loadTranslationTable{
  ["xuanhua_axe"] = "宣花斧",
  [":xuanhua_axe"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：3<br/>"..
  "<b>武器技能</b>：锁定技，当你使用【杀】指定第一个目标时，你令与其距离为1的另一名角色成为此【杀】的额外目标。",
}

local baibi_dagger = fk.CreateCard{
  name = "&baibi_dagger",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 1,
  equip_skill = "#baibi_dagger_skill",
}
extension:addCardSpec("baibi_dagger", Card.Spade, 2)
Fk:loadTranslationTable{
  ["baibi_dagger"] = "百辟双匕",
  [":baibi_dagger"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：1<br/>"..
  "<b>武器技能</b>：锁定技，当你使用【杀】指定与你性别不同的一名角色为目标后，若你没有手牌，此【杀】伤害+1。",
}

local chunqiu_brush = fk.CreateCard{
  name = "&chunqiu_brush",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "chunqiu_brush_skill&",
  on_uninstall = function(self, room, player)
    Treasure.onUninstall(self, room, player)
    player:setSkillUseHistory("chunqiu_brush_skill&", 0, Player.HistoryPhase)
  end,
}
extension:addCardSpec("chunqiu_brush", Card.Heart, 5)
Fk:loadTranslationTable{
  ["chunqiu_brush"] = "春秋笔",
  [":chunqiu_brush"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：出牌阶段限一次，你可以随机选择一项，然后你选择一名角色，其从此项开始正序或逆序执行以下效果：<br>"..
  "起：失去1点体力；<br>承：摸已损失体力值张牌；<br>转：回复1点体力；<br>合：弃置已损失体力值张手牌。<br>"..
  "此牌离开你的装备区后销毁。",
}

local soul__crossbow = fk.CreateCard{
  name = "&soul__crossbow",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 1,
  equip_skill = "#soul__crossbow_skill",
}
extension:addCardSpec("soul__crossbow")
Fk:loadTranslationTable{
  ["soul__crossbow"] = "魂·诸葛连弩",
  [":soul__crossbow"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：1<br/>"..
  "<b>武器技能</b>：你使用【杀】无次数限制。当你使用【杀】指定目标后，你可以令任意名死亡角色依次观看目标角色的手牌并可以重铸其中一张牌。",
  ["#soul__crossbow_skill"] = "魂·诸葛连弩",
  ["#soul__crossbow-choose"] = "魂·诸葛连弩：你可以令任意名死亡角色依次观看 %dest 手牌并可以重铸其中一张牌",
  ["#soul__crossbow-recast"] = "魂·诸葛连弩：你可以重铸 %dest 的一张手牌",
}

local soul__eight_diagram = fk.CreateCard{
  name = "&soul__eight_diagram",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
  equip_skill = "#soul__eight_diagram_skill",
}
extension:addCardSpec("soul__eight_diagram")
Fk:loadTranslationTable{
  ["soul__eight_diagram"] = "魂·八卦阵",
  [":soul__eight_diagram"] = "装备牌·防具<br/>"..
  "<b>防具技能</b>：当你需要使用或打出【闪】时，你可以进行判定，若结果为红色，你视为使用或打出一张【闪】；判定前你可以令一名死亡角色卜算3。",
  ["#soul__eight_diagram_skill"] = "魂·八卦阵",
  ["#soul__eight_diagram-choose"] = "魂·八卦阵：你可以令一名死亡角色卜算3",
}

local lingling_horse = fk.CreateCard{
  name = "&lingling_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeOffensiveRide,
  equip_skill = "#lingling_horse_skill",
}
extension:addCardSpec("lingling_horse")
Fk:loadTranslationTable{
  ["lingling_horse"] = "軨軨",
  [":lingling_horse"] = "装备牌·坐骑<br/>"..
  "<b>坐骑技能</b>：你计算与其他角色的距离-2。准备阶段，你须对一名角色造成1点雷电伤害。"..
  "每轮结束时，所有死亡角色同时秘密选择上家或下家，然后按死亡前后顺序依次将此牌移动至选择角色的装备区。",
  ["#lingling_horse_skill"] = "軨軨",
  ["#lingling_horse-choose"] = "軨軨：你须对一名角色造成1点雷电伤害",
  ["#lingling_horse-choice"] = "请选择将【軨軨】移动至你的上家或下家",
  ["lingling_horse_last"] = "上家",
  ["lingling_horse_next"] = "下家",
}

local huhai_brush = fk.CreateCard{
  name = "&huhai_brush",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#huhai_brush_skill",
  on_install = function(self, room, player)
    Treasure.onInstall(self, room, player)
    room:setPlayerMark(player, "@huhai_brush", { "wei", "shu", "wu", "qun" })
  end,
  on_uninstall = function(self, room, player)
    Treasure.onUninstall(self, room, player)
    room:setPlayerMark(player, "@huhai_brush", 0)
  end,
}
extension:addCardSpec("huhai_brush", Card.Spade, 5)
Fk:loadTranslationTable{
  ["huhai_brush"] = "湖海笔",
  [":huhai_brush"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：结束阶段或当此牌置入你的装备区时，你可以调整笔上势力的顺序；笔上相邻势力的角色互相造成的伤害+1；此牌离开你的装备区时销毁。",
  ["#huhai_brush_skill"] = "湖海笔",
  ["#huhai_brush-choice"] = "湖海笔：你可以按照点击顺序调整势力，相邻势力的角色互相造成伤害+1",
  ["@huhai_brush"] = "",
}

local huajing_e_sword = fk.CreateCard{
  name = "&huajing_e_sword",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 3,
  equip_skill = "#huajing_e_sword_skill",
}
extension:addCardSpec("huajing_e_sword")
Fk:loadTranslationTable{
  ["huajing_e_sword"] = "剑",
  [":huajing_e_sword"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：锁定技，你使用【杀】指定目标后，弃置其两张手牌。",
  ["#huajing_e_sword_skill"] = "剑",
  ["#huajing_e_sword-discard"] = "弃置 %dest 两张手牌",
}

local huajing_e_blade = fk.CreateCard{
  name = "&huajing_e_blade",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#huajing_e_blade_skill",
}
extension:addCardSpec("huajing_e_blade")
Fk:loadTranslationTable{
  ["huajing_e_blade"] = "刀",
  [":huajing_e_blade"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：锁定技，你使用【杀】造成伤害时，若其没有手牌，此伤害+1。",
  ["#huajing_e_blade_skill"] = "刀",
}

local huajing_e_axe = fk.CreateCard{
  name = "&huajing_e_axe",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 3,
  equip_skill = "#huajing_e_axe_skill",
}
extension:addCardSpec("huajing_e_axe")
Fk:loadTranslationTable{
  ["huajing_e_axe"] = "斧",
  [":huajing_e_axe"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：3<br/>"..
  "<b>武器技能</b>：锁定技，你使用【杀】被【闪】抵消时，对目标角色造成1点伤害。",
  ["#huajing_e_axe_skill"] = "斧",
}

local huajing_e_halberd = fk.CreateCard{
  name = "&huajing_e_halberd",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 4,
  equip_skill = "#huajing_e_halberd_skill",
}
extension:addCardSpec("huajing_e_halberd")
Fk:loadTranslationTable{
  ["huajing_e_halberd"] = "戟",
  [":huajing_e_halberd"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：4<br/>"..
  "<b>武器技能</b>：锁定技，你使用【杀】造成伤害时，你摸一张牌。",
  ["#huajing_e_halberd_skill"] = "戟",
}

local huajing_e_lance = fk.CreateCard{
  name = "&huajing_e_lance",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 3,
  equip_skill = "#huajing_e_lance_skill",
}
extension:addCardSpec("huajing_e_lance")
Fk:loadTranslationTable{
  ["huajing_e_lance"] = "枪",
  [":huajing_e_lance"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：3<br/>"..
  "<b>武器技能</b>：锁定技，你使用的黑色【杀】结算结束后，从额外牌堆或弃牌堆获得一张【闪】。",
  ["#huajing_e_lance_skill"] = "枪",
  ["#huajing_e_lance-prey"] = "获得一张【闪】",
}

local huajing_e_bow = fk.CreateCard{
  name = "&huajing_e_bow",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 5,
  equip_skill = "#huajing_e_bow_skill",
}
extension:addCardSpec("huajing_e_bow")
Fk:loadTranslationTable{
  ["huajing_e_bow"] = "弓",
  [":huajing_e_bow"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：5<br/>"..
  "<b>武器技能</b>：锁定技，你使用【杀】造成伤害后，弃置其装备区里的一张牌。",
  ["#huajing_e_bow_skill"] = "弓",
  ["#huajing_e_bow-discard"] = "弃置 %dest 装备区里的一张牌",
}

local demon_slayer_sword = fk.CreateCard{
  name = "&demon_slayer_sword",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 2,
  equip_skill = "#demon_slayer_sword_skill",
}
extension:addCardSpec("demon_slayer_sword", Card.Spade, 6)
Fk:loadTranslationTable{
  ["demon_slayer_sword"] = "斩鬼剑",
  [":demon_slayer_sword"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：锁定技，你使用转化【杀】无次数限制。",
  ["#demon_slayer_sword_skill"] = "斩鬼剑",
}

local jingxiang_golden_age = fk.CreateCard{
  name = "&jingxiang_golden_age",
  type = Card.TypeTrick,
  skill = "jingxiang_golden_age_skill",
  multiple_targets = true,
}
extension:addCardSpec("jingxiang_golden_age", Card.Heart, 5)
Fk:loadTranslationTable{
  ["jingxiang_golden_age"] = "荆襄盛世",
  [":jingxiang_golden_age"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：X名其他角色（X为场上势力数）<br/>"..
  "<b>效果</b>：你亮出牌堆顶存活角色张数的牌，目标角色依次获得其中一张牌，你获得其余的牌。",
}

local bearing_down_border = fk.CreateCard{
  name = "&bearing_down_border",
  type = Card.TypeTrick,
  skill = "bearing_down_border_skill",
}
extension:addCardSpec("bearing_down_border")
Fk:loadTranslationTable{
  ["bearing_down_border"] = "大军压境",
  [":bearing_down_border"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：除目标角色以外的所有角色依次可以将一张牌当无距离次数限制的【杀】对其使用。",

  ["bearing_down_border_skill"] = "大军压境",
  ["#bearing_down_border_skill"] = "选择一名角色，除其以外的所有角色可以将一张牌当【杀】对其使用",
}

local at_one_fling = fk.CreateCard{
  name = "&at_one_fling",
  type = Card.TypeTrick,
  skill = "at_one_fling_skill",
}
extension:addCardSpec("at_one_fling", Card.Spade, 1)
extension:addCardSpec("at_one_fling", Card.Heart, 2)
extension:addCardSpec("at_one_fling", Card.Club, 12)
extension:addCardSpec("at_one_fling", Card.Diamond, 13)
Fk:loadTranslationTable{
  ["at_one_fling"] = "一鼓作气",
  [":at_one_fling"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：你<br/>"..
  "<b>效果</b>：你本回合使用牌无距离和次数限制。",

  ["at_one_fling_skill"] = "一鼓作气",
  ["#at_one_fling_skill"] = "你本回合使用牌无距离和次数限制",
}

local connect_everything = fk.CreateCard{
  name = "&connect_everything",
  type = Card.TypeTrick,
  skill = "connect_everything_skill",
}
extension:addCardSpec("connect_everything", Card.Club, 1)
Fk:loadTranslationTable{
  ["connect_everything"] = "万物智联",
  [":connect_everything"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：你<br/>"..
  "<b>效果</b>：你重新分配所有角色的装备牌，以此法获得/失去牌的角色回复/消耗1点能量。",

  ["connect_everything_skill"] = "万物智联",
  ["#connect_everything_skill"] = "重新分配场上所有装备牌，获得装备的角色回复能量，失去装备的角色消耗能量",
  ["#connect_everything-give"] = "万物智联：重新分配装备牌，获得装备的角色回复能量，失去装备的角色消耗能量",
}

local caning_whip = fk.CreateCard{
  name = "&caning_whip",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 1,
  equip_skill = "#caning_whip_skill",
  special_skills = {"change_whip_subtype"},
}
extension:addCardSpec("caning_whip", Card.Spade, 9)
Fk:loadTranslationTable{
  ["caning_whip"] = "刑鞭",
  [":caning_whip"] = "装备牌·任一类别<br/>"..
  "<b>装备技能</b>：锁定技，你的装备区内每有一张【刑鞭】，你的攻击范围便+1；<br>出牌阶段开始时，田钏指定除你以外的一名角色，"..
  "本回合结束阶段，若你本回合未对该角色使用过【杀】或未对该角色造成过伤害，你对自己造成1点伤害。",
}

local populace1 = fk.CreateCard{
  name = "&spade__populace",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  dynamic_equip_skills = function (self, player)
    if player then
      local skill_name = "#"..self:getSuitString().."__populace_skill"
      if Fk.skills[skill_name] == nil then
        skill_name = "#spade__populace_skill"
      end
      return {Fk.skills[skill_name]}
    end
  end,
}
extension:addCardSpec("spade__populace", Card.Spade, 1)
Fk:loadTranslationTable{
  ["spade__populace"] = "众",
  [":spade__populace"] = "装备牌·武器/防具/坐骑<br/>"..
  "<b>装备技能</b>：锁定技，你造成的雷电伤害+1，你受到的雷电伤害-1。",
}

local populace2 = fk.CreateCard{
  name = "&heart__populace",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
  dynamic_equip_skills = function (self, player)
    if player then
      local skill_name = "#"..self:getSuitString().."__populace_skill"
      if Fk.skills[skill_name] == nil then
        skill_name = "#heart__populace_skill"
      end
      return {Fk.skills[skill_name]}
    end
  end,
}
extension:addCardSpec("heart__populace", Card.Heart, 1)
Fk:loadTranslationTable{
  ["heart__populace"] = "众",
  [":heart__populace"] = "装备牌·武器/防具/坐骑<br/>"..
  "<b>装备技能</b>：锁定技，你出牌阶段使用【杀】次数上限+1，你使用【杀】无距离限制。",
}

local populace3 = fk.CreateCard{
  name = "&club__populace",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeDefensiveRide,
  dynamic_equip_skills = function (self, player)
    if player then
      local skill_name = "#"..self:getSuitString().."__populace_skill"
      if Fk.skills[skill_name] == nil then
        skill_name = "#club__populace_skill"
      end
      return {Fk.skills[skill_name]}
    end
  end,
}
extension:addCardSpec("club__populace", Card.Club, 1)
Fk:loadTranslationTable{
  ["club__populace"] = "众",
  [":club__populace"] = "装备牌·武器/防具/坐骑<br/>"..
  "<b>装备技能</b>：锁定技，摸牌阶段，你额外摸一张牌；你的手牌上限+1。",
}

local populace4 = fk.CreateCard{
  name = "&diamond__populace",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeOffensiveRide,
  dynamic_equip_skills = function (self, player)
    if player then
      local skill_name = "#"..self:getSuitString().."__populace_skill"
      if Fk.skills[skill_name] == nil then
        skill_name = "#diamond__populace_skill"
      end
      return {Fk.skills[skill_name]}
    end
  end,
}
extension:addCardSpec("diamond__populace", Card.Diamond, 1)
Fk:loadTranslationTable{
  ["diamond__populace"] = "众",
  [":diamond__populace"] = "装备牌·武器/防具/坐骑<br/>"..
  "<b>装备技能</b>：锁定技，当你受到伤害后，你摸两张牌。",
}

local horsewhip = fk.CreateCard{
  name = "&horsewhip",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  dynamic_equip_skills = function(self, player)
    if player then
      return table.map(player:getTableMark("@horsewhip"), Util.Name2SkillMapper)
    end
  end,
  on_uninstall = function(self, room, player)
    Weapon.onUninstall(self, room, player)
    room:setPlayerMark(player, "@horsewhip", 0)
  end,
}
extension:addCardSpec("horsewhip", Card.Heart, 13)
Fk:loadTranslationTable{
  ["horsewhip"] = "马鞭",
  [":horsewhip"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：锁定技，若称号为“赛马酱”的角色因变身技将此牌置于你的装备区，你视为拥有其武将牌上的第一个技能，直到此牌离开你的装备区。",
  ["@horsewhip"] = "",
}

local ofl__horsewhip = fk.CreateCard{
  name = "&ofl__horsewhip",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#ofl__horsewhip_skill",
}
extension:addCardSpec("ofl__horsewhip", Card.Heart, 13)
Fk:loadTranslationTable{
  ["ofl__horsewhip"] = "马鞭",
  [":ofl__horsewhip"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：锁定技，当此牌或坐骑牌离开你的装备区时，你选择是否减1点体力上限，防止之。",
}

local armillary_sphere = fk.CreateCard{
  name = "&ofl__armillary_sphere",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#ofl__armillary_sphere_skill",
}
extension:addCardSpec("ofl__armillary_sphere", Card.Diamond, 1)
extension:addCardSpec("ofl__armillary_sphere", Card.Diamond, 3)
extension:addCardSpec("ofl__armillary_sphere", Card.Diamond, 10)
extension:addCardSpec("ofl__armillary_sphere", Card.Diamond, 12)
Fk:loadTranslationTable{
  ["ofl__armillary_sphere"] = "浑天仪",
  [":ofl__armillary_sphere"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：锁定技，你从装备区里失去此牌时，你摸两张牌并展示，若没有锦囊牌则你再摸一张牌。当你受到伤害时，销毁此牌并防止之。",
  ["#ofl__armillary_sphere_skill"] = "浑天仪",
}

local qiansiweiyang = fk.CreateCard{
  name = "&qiansiweiyang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#qiansiweiyang_skill",
  on_install = function(self, room, player)
    Treasure.onInstall(self, room, player)
    local src = self:getMark("qiansiweiyang")
    if src ~= 0 then
      room:setPlayerMark(player, "qiansiweiyang", src)
      room:setPlayerMark(player, "qiansiweiyang_orig", player.role)
      src = room:getPlayerById(src)
      local role = src.role
      if role == "lord" then
        role = "loyalist"
      end
      room:changeRole(player, role)
    end
  end,
  on_uninstall = function(self, room, player)
    Treasure.onUninstall(self, room, player)
    room:setPlayerMark(player, "qiansiweiyang", 0)
    local role = player:getMark("qiansiweiyang_orig")
    if role ~= 0 then
      room:changeRole(player, role)
    end
    room:setPlayerMark(player, "qiansiweiyang_orig", 0)
  end,
}
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
extension:addCardSpec("qiansiweiyang", Card.Spade, 1)
Fk:loadTranslationTable{
  ["qiansiweiyang"] = "牵丝未央",
  [":qiansiweiyang"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：只要此牌存在于你的装备区，你成为“提线”角色，若你是“提线”角色，你的胜利条件改为与貂蝉相同；"..
  "你使用基本牌和普通锦囊牌时，你可以减1点体力上限令此牌额外结算一次。你的回合结束时，神貂蝉获得本回合所有进入弃牌堆的牌。",
  ["#qiansiweiyang_skill"] = "牵丝未央",
  ["#qiansiweiyang-invoke"] = "牵丝未央：是否减1点体力上限，令%arg额外结算一次？",
}

extension:loadCardSkels {
  shzj__burning_camps,
  destroy_indiscrimintely,
  cure_poison_with_poison,
  soul_return,

  shzj__dragon_phoenix,
  imperial_sword,
  iron_bud,
  xuanhua_axe,
  baibi_dagger,
  chunqiu_brush,
  soul__crossbow,
  soul__eight_diagram,
  lingling_horse,
  huhai_brush,
  huajing_e_sword,
  huajing_e_blade,
  huajing_e_axe,
  huajing_e_halberd,
  huajing_e_lance,
  huajing_e_bow,
  demon_slayer_sword,

  jingxiang_golden_age,
  bearing_down_border,
  at_one_fling,
  connect_everything,

  caning_whip,
  populace1,
  populace2,
  populace3,
  populace4,
  horsewhip,
  ofl__horsewhip,
  armillary_sphere,
  qiansiweiyang,
}

return extension
