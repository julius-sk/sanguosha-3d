local extension = Package("mini_ambition")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_ambition/skills")

Fk:loadTranslationTable{
  ["mini_ambition"] = "小程序-志",
  ["miniamb"] = "志",
  ["miniamb2"] = "志",
}

General:new(extension, "miniamb__caocao", "wei", 4):addSkills { "jishic", "ercai", "quanshi" }
Fk:loadTranslationTable{
  ["miniamb__caocao"] = "志曹操",
  ["#miniamb__caocao"] = "挟天饲壑",
  ["illustrator:miniamb__caocao"] = "匠人绘",

  ["~miniamb__caocao"] = "可叹壮志难酬，有愧昔日之愿。",
}

local caocao2 = General:new(extension, "miniamb2__caocao", "wei", 4)
caocao2.hidden = true
caocao2:addSkills { "jishic", "ercai", "quanshi" }
Fk:loadTranslationTable{
  ["miniamb2__caocao"] = "志曹操",
  ["#miniamb2__caocao"] = "挟天饲壑",
  ["illustrator:miniamb2__caocao"] = "匠人绘",

  ["$jishic_miniamb2__caocao1"] = "魏室方兴，孤当再造广厦，以纳天下！",
  ["$jishic_miniamb2__caocao2"] = "开土垦田，徙民戍边，万民当念孤之匡济！",
  ["$ercai_miniamb2__caocao1"] = "孤有大功于汉室，当效齐桓以霸天下！",
  ["$ercai_miniamb2__caocao2"] = "孤荡平天下，功盖寰宇，可当复汉之栋梁乎？",
  ["$quanshi_miniamb2__caocao1"] = "孤以权总天下，挟天子慑之，违者皆为叛臣！",
  ["$quanshi_miniamb2__caocao2"] = "翦伐叛臣，肃清万里，当代天子以治天下！",
  ["~miniamb2__caocao"] = "犹忆当年壮志，老来几度惊觉……",
}

General:new(extension, "miniamb__caojie", "qun", 3, 3, General.Female):addSkills { "weiqi", "xiangyi" }
Fk:loadTranslationTable{
  ["miniamb__caojie"] = "志曹节",
  ["#miniamb__caojie"] = "悖怙铭节",
  ["illustrator:miniamb__caojie"] = "君桓文化",

  ["~miniamb__caojie"] = "能与陛下共济山阳，吾了无遗憾矣。",
}

General:new(extension, "miniamb__zhangjiao", "qun", 4):addSkills { "zhongxin", "tianqiz" }
Fk:loadTranslationTable{
  ["miniamb__zhangjiao"] = "志张角",
  ["#miniamb__zhangjiao"] = "承命黄天",
  ["illustrator:miniamb__zhangjiao"] = "凝聚永恒",

  ["~miniamb__zhangjiao"] = "集万民之志，亦溃散至此……",
}

General:new(extension, "miniamb__fuhuanghou", "qun", 3, 3, General.Female):addSkills { "weiluanf", "qujian", "shutui" }
Fk:loadTranslationTable{
  ["miniamb__fuhuanghou"] = "志伏皇后",
  ["#miniamb__fuhuanghou"] = "穷翊之鸾",
  ["illustrator:miniamb__fuhuanghou"] = "君桓文化",

  ["~miniamb__fuhuanghou"] = "妾知陛下之苦，心中亦不曾怨……",
}

General:new(extension, "miniamb__sunquan", "wu", 4):addSkills { "chengfan", "zhenxian", "lihai" }
Fk:loadTranslationTable{
  ["miniamb__sunquan"] = "志孙权",
  --["#miniamb__sunquan"] = "",

  ["~miniamb__sunquan"] = "权难承父兄壮志，有愧众卿。",
}

local sunquan2 = General:new(extension, "miniamb2__sunquan", "wu", 4)
sunquan2.hidden = true
sunquan2:addSkills { "chengfan", "zhenxian", "lihai" }
Fk:loadTranslationTable{
  ["miniamb2__sunquan"] = "志孙权",
  --["#miniamb2__sunquan"] = "",

  ["$chengfan_miniamb2__sunquan1"] = "而今带甲百万，父兄壮志成矣。",
  ["$chengfan_miniamb2__sunquan2"] = "浮江万艘，江汉为池，欲与诸公会猎！",
  ["$zhenxian_miniamb2__sunquan1"] = "孤统度内外，卿等各尽其才。",
  ["$zhenxian_miniamb2__sunquan2"] = "通士族举贤任能，安黎庶联夷抚越。",
  ["~miniamb2__sunquan"] = "合肥一败，吾志终止于此……",
}

General:new(extension, "miniamb__xushi", "wu", 3, 3, General.Female):addSkills { "luchou", "shizhu" }
Fk:loadTranslationTable{
  ["miniamb__xushi"] = "志徐氏",
  ["#miniamb__xushi"] = "节义双全",

  ["~miniamb__xushi"] = "夫仇既报，已全此心。",
}

local xushi2 = General:new(extension, "miniamb2__xushi", "wu", 3, 3, General.Female)
xushi2.hidden = true
xushi2:addSkills { "luchou", "shizhu" }
Fk:loadTranslationTable{
  ["miniamb2__xushi"] = "志徐氏",
  ["#miniamb2__xushi"] = "妆成愿遂",

  ["$luchou_miniamb2__xushi1"] = "二位将军，此时不除贼子，更待何时！",
  ["$luchou_miniamb2__xushi2"] = "夫死岂可无悲，强颜伪笑乃为今日除贼也。",
  ["$shizhu_miniamb2__xushi1"] = "今日之哭，非惧死也，恨不能手刃逆贼耳！",
  ["$shizhu_miniamb2__xushi2"] = "必取逆贼之首，以奠我夫之灵！",
  ["~miniamb2__xushi"] = "妾得报大仇，死无憾矣。",
}

General:new(extension, "miniamb__zhushixing", "wei", 3):addSkills { "xunjing", "mini__qiusuo" }
Fk:loadTranslationTable{
  ["miniamb__zhushixing"] = "志朱士行",
  --["#miniamb__zhushixing"] = "",

  ["~miniamb__zhushixing"] = "八般戒律，何阻世间千般业障。",
}

General:new(extension, "miniamb__caopi", "wei", 3):addSkills { "mini__mingdian", "maizhi", "mini__weizhu" }
Fk:loadTranslationTable{
  ["miniamb__caopi"] = "志曹丕",

  ["~miniamb__caopi"] = "",
}

--General:new(extension, "miniamb__liubei", "shu", 4):addSkills { "zhaoyi", "gongzhi", "tonggan" }
Fk:loadTranslationTable{
  ["miniamb__liubei"] = "志刘备",

  ["~miniamb__liubei"] = "",

  ["zhaoyi"] = "昭义",
  [":zhaoyi"] = "每轮每项限一次，与你距离1以内的角色受到伤害时，你可以选择一项：1.将此伤害转移给你；2.令此伤害值-1："..
  "3.弃置伤害来源两张牌；4.<a href='#StormOption'>强攻</a>：伤害来源下次受到的伤害+1。",
  ["gongzhi"] = "共志",
  [":gongzhi"] = "每轮开始时，你可以选择至多两名其他角色并指定一个目标直到本轮结束，每当你或这两名角色对此目标造成伤害后，"..
  "你获得两张点数2~5的牌，然后你可以交给造成伤害的角色至多两张牌。若你获得牌中有装备牌，你可以使用之。",
  ["tonggan"] = "同甘",
  [":tonggan"] = "锁定技，场上有“共志”的角色的空置装备栏视为装备与你对应装备栏中相同牌名的牌。",
}

General:new(extension, "miniamb__caozhi", "wei", 3):addSkills { "gaoshic", "shimin" }
Fk:loadTranslationTable{
  ["miniamb__caozhi"] = "志曹植",

  ["~miniamb__caozhi"] = "",
}

General:new(extension, "miniamb__liushan", "shu", 3):addSkills { "tuzhi", "shiyu" }
Fk:loadTranslationTable{
  ["miniamb__liushan"] = "志刘禅",

  ["~miniamb__liushan"] = "",
}

General:new(extension, "miniamb__xiahouhui", "wei", 3, 3, General.Female):addSkills { "jieqing", "xiangzhi", "zheyuan" }
Fk:loadTranslationTable{
  ["miniamb__xiahouhui"] = "志夏侯徽",

  ["~miniamb__xiahouhui"] = "",
}

General:new(extension, "miniamb__jiangwei", "shu", 4):addSkills { "ruping", "jueyij" }
Fk:loadTranslationTable{
  ["miniamb__jiangwei"] = "志姜维",

  ["~miniamb__jiangwei"] = "",
}

--General:new(extension, "miniamb__fazheng", "shu", 3):addSkills { "huaice", "fuhong" }
Fk:loadTranslationTable{
  ["miniamb__fazheng"] = "志法正",

  ["~miniamb__fazheng"] = "",

  ["huaice"] = "怀策",
  [":huaice"] = "一级：出牌阶段限一次，你可以从牌堆或弃牌堆中随机获得X张锦囊牌（X=体力上限-手牌数）。<br>"..
  "⬤　二级：出牌阶段限一次，你可以从牌堆或弃牌堆中随机获得等同于体力值张锦囊牌，这些牌不计入本回合手牌上限。",
  ["fuhong"] = "附鸿",
  [":fuhong"] = "<a href='GrowUpSkill'>成器技</a>，准备阶段，选择一名其他角色，令其至多四张手牌与自己等量张手牌做交换"..
  "（至多交换等同于你选择牌数次）。若你手牌类型因此：1.增加，你视为拥有〖致用〗直到本回合结束；2.减少或不变，你升级〖怀策〗直到本回合结束。"..
  "进学：目标角色失去所有因此获得的牌。",
  ["mini__zhiyong"] = "致用",
  [":mini__zhiyong"] = "每回合每种牌名限一次，你可以将两张锦囊牌当做任意一张基本牌或普通锦囊牌使用。"..
  "当你回合内第二次使用一种牌名的普通锦囊牌结算结束后，你可以令上次发动〖附鸿〗选择的目标获得此牌或弃置所有锦囊牌。",
}

--General:new(extension, "miniamb__yanghu", "qun", 4):addSkills { "huaice", "yuansi", "yilve" }
Fk:loadTranslationTable{
  ["miniamb__yanghu"] = "志羊祜",

  ["~miniamb__yanghu"] = "",

  ["suigong"] = "绥攻",
  [":suigong"] = "出牌阶段限一次，你可以重铸装备区里的一张牌，然后可以选择一项：1.弃置攻击范围外的一名其他角色场上的一张牌；"..
  "2.获得攻击范围内的一名其他角色的一张手牌。",
  ["yuansi"] = "远思",
  [":yuansi"] = "摸牌阶段结束时，你可以将至多一张本阶段摸的牌置于牌堆底，然后选择一项：1.出牌阶段使用【杀】的次数永久+1；"..
  "2.摸牌阶段摸牌数永久+2；3.背水：减1点体力上限。（每个选项至多选择三次）",
  ["yilve"] = "遗略",
  [":yilve"] = "当你死亡时，你可以令一名其他角色接下来的两个回合内的摸牌阶段改为从牌堆底摸牌。",
}

return extension
