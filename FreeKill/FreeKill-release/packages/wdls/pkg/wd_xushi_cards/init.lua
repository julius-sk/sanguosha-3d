-- SPDX-License-Identifier: GPL-3.0-or-later

local extension = Package:new("wd_xushi_cards", Package.CardPack)
extension.extensionName = "wdls"

extension:loadSkillSkelsByPath("./packages/wdls/pkg/wd_xushi_cards/skills")

Fk:loadTranslationTable{
  ["wd_xushi_cards"] = "玩点-虚实篇",
}

fk.wdPoisonDamage = "wdPoison_damage"
Fk:addDamageNature(fk.wdPoisonDamage, "wdPoison_damage")

extension:addCardSpec("slash", Card.Spade, 6)
extension:addCardSpec("slash", Card.Diamond, 9)
extension:addCardSpec("wd_poison__slash", Card.Spade, 9)
extension:addCardSpec("wd_poison__slash", Card.Heart, 9)
extension:addCardSpec("wd_poison__slash", Card.Club, 4)
extension:addCardSpec("wd_poison__slash", Card.Club, 10)
extension:addCardSpec("jink", Card.Heart, 6)
extension:addCardSpec("jink", Card.Diamond, 3)
extension:addCardSpec("jink", Card.Diamond, 11)
extension:addCardSpec("peach", Card.Heart, 5)
extension:addCardSpec("peach", Card.Heart, 7)
extension:addCardSpec("wd_run", Card.Spade, 3)
extension:addCardSpec("wd_run", Card.Heart, 3)
extension:addCardSpec("wd_run", Card.Club, 3)
extension:addCardSpec("wd_run", Card.Club, 6)
extension:addCardSpec("wd_run", Card.Diamond, 6)
--[[extension:addCardSpec("wd_rice", Card.Heart, 10)
extension:addCardSpec("wd_rice", Card.Diamond, 1)
extension:addCardSpec("wd_rice", Card.Diamond, 10)
extension:addCardSpec("wd_gold", Card.Heart, 2)
extension:addCardSpec("wd_gold", Card.Diamond, 2)]]

extension:addCardSpec("iron_chain", Card.Spade, 4)
--extension:addCardSpec("wd_borrow_arrows", Card.Spade, 13)
--extension:addCardSpec("wd_borrow_arrows", Card.Diamond, 13)
extension:addCardSpec("wd_stop_thirst", Card.Club, 8)
extension:addCardSpec("wd_stop_thirst", Card.Club, 11)
extension:addCardSpec("wd_let_off_enemy", Card.Spade, 8)
extension:addCardSpec("wd_let_off_enemy", Card.Heart, 8)
extension:addCardSpec("wd_let_off_enemy", Card.Diamond, 7)
extension:addCardSpec("wd_let_off_enemy", Card.Diamond, 8)
--[[extension:addCardSpec("wd_arrange_soldiers", Card.Heart, 4)
extension:addCardSpec("wd_arrange_soldiers", Card.Diamond, 4)
extension:addCardSpec("wd_lure_in_deep", Card.Spade, 11)
extension:addCardSpec("wd_lure_in_deep", Card.Spade, 12)
extension:addCardSpec("wd_lure_in_deep", Card.Club, 9)
extension:addCardSpec("wd__drowning", Card.Spade, 1)
extension:addCardSpec("wd__drowning", Card.Club, 1)
extension:addCardSpec("wd__drowning", Card.Club, 7)
extension:addCardSpec("wd_save_energy", Card.Heart, 11)

extension:addCardSpec("wd_seven_stars_sword", Card.Spade, 7)
extension:addCardSpec("wd_sun_moon_halberd", Card.Club, 12)
extension:addCardSpec("wd_sun_moon_halberd", Card.Heart, 13)
extension:addCardSpec("wd__breastplate", Card.Club, 1)]]
extension:addCardSpec("wd_baihu", Card.Diamond, 5)
extension:addCardSpec("wd_crossbow_tank", Card.Spade, 10)

local wd_poison__slash = fk.CreateCard{
  name = "wd_poison__slash",
  type = Card.TypeBasic,
  skill = "wd_poison__slash_skill",
  is_damage_card = true,
}
Fk:loadTranslationTable{
  ["wd_poison__slash"] = "毒杀",
  [":wd_poison__slash"] = "基本牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：攻击范围内的一名角色<br/>"..
  "<b>效果</b>：对目标角色造成1点毒素伤害。<br>"..
  "（一名角色受到毒素伤害而进入的濒死结算中，其不能使用【桃】）。",

  ["wdPoison_damage"] = "毒素",

  ["#wd_poison__slash_skill"] = "选择攻击范围内的一名角色，对其造成1点毒素伤害",
  ["#wd_poison__slash_skill_multi"] = "选择攻击范围内的至多%arg名角色，对这些角色各造成1点毒素伤害",
}

local wd_run = fk.CreateCard{
  name = "wd_run",
  type = Card.TypeBasic,
  skill = "wd_run_skill",
  is_passive = true,
}
Fk:loadTranslationTable{
  ["wd_run"] = "走",
  [":wd_run"] = "基本牌<br/>"..
  "<b>时机</b>：当你成为【杀】或普通锦囊牌的目标后<br/>"..
  "<b>目标</b>：你<br/>"..
  "<b>效果</b>：目标角色展示所有手牌，然后此【杀】或锦囊对目标角色无效。",

  ["wd_run_skill"] = "走",
  ["#wd_run-use"] = "%src 对你使用%arg，你可以使用【走】令此牌对你无效",
}

Fk:loadTranslationTable{
  ["wd_rice"] = "粮",
  [":wd_rice"] = "基本牌<br/>"..
  "<b>时机</b>：弃牌阶段开始时<br/>"..
  "<b>目标</b>：你<br/>"..
  "<b>效果</b>：目标角色摸一张牌，然后其此回合手牌上限无限。",

  ["#wd_rice-use"] = "你可以使用【粮】，摸一张牌且本回合手牌上限无限",
}

Fk:loadTranslationTable{
  ["wd_gold"] = "金",
  [":wd_gold"] = "基本牌<br/>"..
  "<b>时机</b>：当你受到其他角色造成的伤害时<br/>"..
  "<b>目标</b>：伤害来源<br/>"..
  "<b>效果</b>：目标角色获得此牌，防止此伤害。",

  ["#wd_gold-use"] = "你可以使用【金】，令伤害来源 %dest 获得【金】，防止你受到的伤害",
}

Fk:loadTranslationTable{
  ["wd_borrow_arrows"] = "草船借箭",
  [":wd_borrow_arrows"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名有手牌的其他角色<br/>"..
  "<b>效果</b>：目标选择一项：1.将至少一张【杀】交给你，若其中有火【杀】，其对你造成1点火属性伤害；2.令你观看其手牌并弃置其中一张牌，"..
  "若如此做，其手牌于此回合内对所有角色可见。",
}

local wd_stop_thirst = fk.CreateCard{
  name = "wd_stop_thirst",
  type = Card.TypeTrick,
  skill = "wd_stop_thirst_skill",
}
Fk:loadTranslationTable{
  ["wd_stop_thirst"] = "望梅止渴",
  [":wd_stop_thirst"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：若目标是手牌最少的角色，其摸两张牌；然后若目标是体力值最小的角色，其回复1点体力。",

  ["wd_stop_thirst_skill"] = "望梅止渴",
  ["#wd_stop_thirst_skill"] = "选择一名角色，若其手牌最少则摸两张牌，若其体力最少则回复1点体力",
}

local wd_let_off_enemy = fk.CreateCard{
  name = "wd_let_off_enemy",
  type = Card.TypeTrick,
  skill = "wd_let_off_enemy_skill",
}
Fk:loadTranslationTable{
  ["wd_let_off_enemy"] = "欲擒故纵",
  [":wd_let_off_enemy"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名其他角色<br/>"..
  "<b>效果</b>：目标角色摸一张牌，然后你对其执行下列一种牌的效果：【过河拆桥】、【决斗】、【火攻】。",

  ["wd_let_off_enemy_skill"] = "欲擒故纵",
  ["#wd_let_off_enemy_skill"] = "选择一名其他角色，令其摸一张牌，然后对其执行【过河拆桥】【决斗】或【火攻】效果",
}

Fk:loadTranslationTable{
  ["wd_lure_in_deep"] = "诱敌深入",
  [":wd_lure_in_deep"] = "锦囊牌<br/>"..
  "<b>时机</b>：当【杀】对你生效前<br/>"..
  "<b>目标</b>：此【杀】<br/>"..
  "<b>效果</b>：抵消此【杀】对你产生的效果，然后此【杀】使用者需重复对你使用【杀】直到以此法使用的【杀】对你造成伤害，否则你对其造成1点伤害。",

  ["#wd_lure_in_deep-use"] = "%src 对你使用%arg，你可以使用【诱敌深入】抵消此【杀】并令其重新杀你",
  ["#wd_lure_in_deep-slash"] = "诱敌深入：请继续对 %src 使用【杀】直到对其造成伤害，否则其对你造成1点伤害",
}

Fk:loadTranslationTable{
  ["wd_arrange_soldiers"] = "调兵遣将",
  [":wd_arrange_soldiers"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：所有角色<br/>"..
  "<b>效果</b>：亮出牌堆顶的X张牌（X为角色数的一半，向下取整）。目标角色依次可以用一张手牌替换其中一张牌。结算结束时，"..
  "你将其中任意张牌以任意顺序置于牌堆顶。",
}

Fk:loadTranslationTable{
  ["wd__drowning"] = "水淹七军",
  [":wd__drowning"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：所有其他角色<br/>"..
  "<b>效果</b>：你展示一张手牌，目标角色依次选择一项：1.弃置一张与展示牌类别相同的牌；2.你对其造成1点伤害。",

  ["#wd_drowning-show"] = "请为%arg展示一张手牌",
  ["#wd_drowning-discard"] = "水淹七军：弃置一张%arg，否则受到1点伤害",
}

Fk:loadTranslationTable{
  ["wd_save_energy"] = "养精蓄锐",
  [":wd_arrange_soldiers"] = "延时锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名其他角色<br/>"..
  "<b>效果</b>：将此牌置于目标角色判定区内。其判定阶段进行判定：若结果不为<font color='red'>♦</font>，其跳过弃牌阶段，将此牌置于其判定区。",

  ["#wd_save_energy_skill"] = "对其他角色使用，若判定结果不为<font color='red'>♦</font>，其跳过弃牌阶段",
}

Fk:loadTranslationTable{
  ["wd_seven_stars_sword"] = "七星刀",
  [":wd_seven_stars_sword"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：锁定技，当你使用【杀】指定目标后，目标抵消此【杀】需额外使用一张【闪】；你使用【杀】结算后，若此【杀】未对目标角色造成过伤害，"..
  "其获得你装备区内的【七星刀】。",
}

Fk:loadTranslationTable{
  ["wd_sun_moon_halberd"] = "日月戟",
  [":wd_sun_moon_halberd"] = "装备牌·武器<br/>"..
  "<b>攻击范围</b>：2<br/>"..
  "<b>武器技能</b>：当你使用【杀】指定目标时，你可以增加一个目标（无距离限制且可重复），然后你弃置装备区里的【日月戟】。每回合限一次，"..
  "当【日月戟】不因替换进入弃牌堆后，区域内有【日月戟】的角色获得之。",

  ["#wd_sun_moon_halberd-invoke"] = "日月戟：你可以为此%arg增加一个目标（无距离限制且可重复）",
}

Fk:loadTranslationTable{
  ["wd__breastplate"] = "护心镜",
  [":wd__breastplate"] = "装备牌·防具<br/>"..
  "<b>防具技能</b>：当你受到伤害时，你可以弃置装备区里的【护心镜】，然后防止此伤害；当你失去装备区里的【护心镜】时，你摸一张牌。",

  ["#wd_breastplate_skill-invoke"] = "护心镜：你可以弃置【护心镜】，防止你受到的伤害",
}

local wd_baihu = fk.CreateCard{
  name = "wd_baihu",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeDefensiveRide,
  equip_skill = "#wd_baihu_skill",
}
Fk:loadTranslationTable{
  ["wd_baihu"] = "白鹄",
  [":wd_baihu"] = "装备牌·坐骑<br/>"..
  "<b>坐骑技能</b>：锁定技，其他角色至你的距离+1。",
}

local wd_crossbow_tank = fk.CreateCard{
  name = "wd_crossbow_tank",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeOffensiveRide,
  equip_skill = "#wd_crossbow_tank_skill",
}
Fk:loadTranslationTable{
  ["wd_crossbow_tank"] = "连弩战车",
  [":wd_crossbow_tank"] = "装备牌·坐骑<br/>"..
  "<b>坐骑技能</b>：锁定技，你至其他角色的距离-1；出牌阶段，你使用【杀】次数上限+1。",
}

extension:loadCardSkels {
  wd_poison__slash,
  wd_run,

  wd_stop_thirst,
  wd_let_off_enemy,

  wd_baihu,
  wd_crossbow_tank,
}

return extension
