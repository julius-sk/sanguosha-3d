local extension = Package:new("tenyear_wei")
extension.extensionName = "tenyear"

extension:loadSkillSkelsByPath("./packages/tenyear/pkg/tenyear_wei/skills")

Fk:loadTranslationTable{
  ["tenyear_wei"] = "十周年-威",
  ["ty_wei"] = "威",
}

--威震天下
General:new(extension, "ty_wei__zhangliao", "qun", 4):addSkills { "yuxi", "porong" }
Fk:loadTranslationTable{
  ["ty_wei__zhangliao"] = "威张辽",
  ["#ty_wei__zhangliao"] = "威锐镇西风",
  ["illustrator:ty_wei__zhangliao"] = "鬼画府",
  ["designer:ty_wei__zhangliao"] = "银蛋",

  ["~ty_wei__zhangliao"] = "血染战袍，虽死犹荣，此心无憾！",
}

General:new(extension, "ty_wei__lvbu", "qun", 5):addSkills { "xiaowul", "baguan" }
Fk:loadTranslationTable{
  ["ty_wei__lvbu"] = "威吕布",
  ["#ty_wei__lvbu"] = "虓虎叱北地",
  ["illustrator:ty_wei__lvbu"] = "第七个桔子",

  ["~ty_wei__lvbu"] = "虓虎失落尽，日暮无归途。",
}

General:new(extension, "ty_wei__dongzhuo", "qun", 6):addSkills { "guangyong", "juchui" }
Fk:loadTranslationTable{
  ["ty_wei__dongzhuo"] = "威董卓",
  ["#ty_wei__dongzhuo"] = "魔震西凉",
  ["illustrator:ty_wei__dongzhuo"] = "鬼画府",
  ["cv:ty_wei__dongzhuo"] = "冷泉夜月",

  ["~ty_wei__dongzhuo"] = "半生戎马，不及门阀一语。",
}

General:new(extension, "ty_wei__machao", "qun", 4):addSkills { "ty__zhongtao", "jizhanm" }
Fk:loadTranslationTable{
  ["ty_wei__machao"] = "威马超",
  ["#ty_wei__machao"] = "雄烈盖世",
  ["illustrator:ty_wei__machao"] = "维柯托骑士",

  ["~ty_wei__machao"] = "战马不休，唯死方卧……",
}

General:new(extension, "ty_wei__gongsunzan", "qun", 4):addSkills { "juxi", "ty__zhuitao" }
Fk:loadTranslationTable{
  ["ty_wei__gongsunzan"] = "威公孙瓒",
  ["#ty_wei__gongsunzan"] = "武勇戾猛",
  ["illustrator:ty_wei__gongsunzan"] = "鬼画府",

  ["~ty_wei__gongsunzan"] = "此身焚尽处，千山震绝嵘！",
}

General:new(extension, "ty_wei__mateng", "qun", 4):addSkills { "heqim", "huirui", "xiaoben" }
Fk:loadTranslationTable{
  ["ty_wei__mateng"] = "威马腾",
  ["#ty_wei__mateng"] = "千骑卷黄沙",
  -- ["illustrator:ty_wei__mateng"] = "",

  ["~ty_wei__mateng"] = "铁骑失其主，天地失其色。",
}

General:new(extension, "ty_wei__caozhang", "wei", 5):addSkills { "kuipan", "ningpao" }
Fk:loadTranslationTable{
  ["ty_wei__caozhang"] = "威曹彰",
  ["#ty_wei__caozhang"] = "功武驰誉",
  -- ["illustrator:ty_wei__caozhang"] = "",

  ["~ty_wei__caozhang"] = "擒虎掣象之臂，终有力竭之时。",
}

--君威盖世
General:new(extension, "ty_wei__sunquan", "wu", 4):addSkills { "woheng", "yuhui" }
Fk:loadTranslationTable{
  ["ty_wei__sunquan"] = "威孙权",
  ["#ty_wei__sunquan"] = "坐断东南",
  ["illustrator:ty_wei__sunquan"] = "鬼画府",

  ["~ty_wei__sunquan"] = "自古许多忧，英雄老来愁……",
}

General:new(extension, "ty_wei__caopi", "wei", 4):addSkills { "sugang", "dianlun", "jiweic" }
Fk:loadTranslationTable{
  ["ty_wei__caopi"] = "威曹丕",
  ["#ty_wei__caopi"] = "威泽四海都",
  ["illustrator:ty_wei__caopi"] = "君桓文化",

  ["~ty_wei__caopi"] = "建平所言八十，谓昼夜也，吾其绝矣。",
}

General:new(extension, "ty_wei__caocao", "wei", 4):addSkills { "duoyue", "junhe", "xiongwei" }
Fk:loadTranslationTable{
  ["ty_wei__caocao"] = "威曹操",
  ["#ty_wei__caocao"] = "山海归心",
  ["illustrator:ty_wei__caocao"] = "君桓文化",

  ["~ty_wei__caocao"] = "孤这一生，何其壮哉，哈哈哈哈！",
}

General:new(extension, "ty_wei__sunce", "wu", 5):addSkills { "zhifeng", "weijings" }
Fk:loadTranslationTable{
  ["ty_wei__sunce"] = "威孙策",
  ["#ty_wei__sunce"] = "勇冠三江势",
  ["illustrator:ty_wei__sunce"] = "米糊PU",
  ["designer:ty_wei__sunce"] = "在下并非人类",

  ["~ty_wei__sunce"] = "恨，不见九鼎，尽刻吴纹。",
}

General:new(extension, "ty_wei__liubei", "shu", 4):addSkills { "liexiang", "rengou" }
Fk:loadTranslationTable{
  ["ty_wei__liubei"] = "威刘备",
  ["#ty_wei__liubei"] = "志昭义烈",
  ["illustrator:ty_wei__liubei"] = "鬼画府",

  ["~ty_wei__liubei"] = "朕不为弟报仇，纵有万里江山，何足为贵！",
}

Fk:loadTranslationTable{
  ["ty_wei__yuanshao"] = "威袁绍",
  --["#ty_wei__yuanshao"] = "",
  --["illustrator:ty_wei__yuanshao"] = "",

  ["~ty_wei__yuanshao"] = "",
  ["weiyuanshao_a"] = "",
  [":weiyuanshao_a"] = "其他角色出牌阶段开始时，若你手牌数全场最多，你可以选择任意张手牌，令其观看你的手牌并弃置其中一张牌，"..
  "若未弃置你选择的牌，你摸选择牌数张牌（至多为5）。若其手牌数全场最多，你摸一张牌，然后展示一张手牌，视为对其使用此牌。",
  ["weiyuanshao_b"] = "",
  [":weiyuanshao_b"] = "出牌阶段每种花色限一次，你可以弃置至多三张同颜色牌，并弃置牌堆顶等量张牌，将这些牌当【万箭齐发】使用。"..
  "此牌结算后，未受到此牌伤害的角色，可以选择其中X张牌获得，你获得其余牌，这些牌无次数限制且不计入手牌上限（X为未受到此牌伤害的角色数）。",
  ["weiyuanshao_c"] = "",
  [":weiyuanshao_c"] = "回合开始时，你可以令其他群雄角色弃置一张牌，点数最大的牌你获得之，并令该角色发动一次弃置至多两张的〖技二〗。",
}

--片羽威凤
General:new(extension, "ty_wei__sunshangxiang", "wu", 3, 3, General.Female):addSkills { "shuren", "saran" }
Fk:loadTranslationTable{
  ["ty_wei__sunshangxiang"] = "威孙尚香",
  ["#ty_wei__sunshangxiang"] = "巽荷绽情",
  ["illustrator:ty_wei__sunshangxiang"] = "黯荧岛",

  ["~ty_wei__sunshangxiang"] = "荷残风住时，无物可赠君。",
}

General:new(extension, "ty_wei__guanyinping", "shu", 4, 4, General.Female):addSkills { "shaowei", "dichou" }
Fk:loadTranslationTable{
  ["ty_wei__guanyinping"] = "威关银屏",
  ["#ty_wei__guanyinping"] = "凋棠醒春薄",
  ["illustrator:ty_wei__guanyinping"] = "黯荧岛",

  ["~ty_wei__guanyinping"] = "不听不听我就不听！",
}

General:new(extension, "ty_wei__xingcai", "shu", 3, 3, General.Female):addSkills { "huangnu", "xiankuang" }
Fk:loadTranslationTable{
  ["ty_wei__xingcai"] = "威张星彩",
  ["#ty_wei__xingcai"] = "帼姿凤舞",
  ["illustrator:ty_wei__xingcai"] = "鬼画府",

  ["~ty_wei__xingcai"] = "陛下良善，请诸公容之辅之。",
}

General:new(extension, "ty_wei__zhurong", "qun", 5, 5, General.Female):addSkills { "qunxiang", "ty__yushou", "hanzu" }
Fk:loadTranslationTable{
  ["ty_wei__zhurong"] = "威祝融",
  ["#ty_wei__zhurong"] = "",
  --["illustrator:ty_wei__zhurong"] = "",

  --["~ty_wei__zhurong"] = "",
}

local weapon__qunxiang = fk.CreateCard{
  name = "&weapon__qunxiang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
}
extension:loadCardSkels{weapon__qunxiang}
extension:addCardSpec("weapon__qunxiang")

local armor__qunxiang = fk.CreateCard{
  name = "&armor__qunxiang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
}
extension:loadCardSkels{armor__qunxiang}
extension:addCardSpec("armor__qunxiang")

local offensive_horse__qunxiang = fk.CreateCard{
  name = "&offensive_horse__qunxiang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeOffensiveRide,
}
extension:loadCardSkels{offensive_horse__qunxiang}
extension:addCardSpec("offensive_horse__qunxiang")

local defensive_horse__qunxiang = fk.CreateCard{
  name = "&defensive_horse__qunxiang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeDefensiveRide,
}
extension:loadCardSkels{defensive_horse__qunxiang}
extension:addCardSpec("defensive_horse__qunxiang")

local treasure__qunxiang = fk.CreateCard{
  name = "&treasure__qunxiang",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
}
extension:loadCardSkels{treasure__qunxiang}
extension:addCardSpec("treasure__qunxiang")
Fk:loadTranslationTable{
  ["weapon__qunxiang"] = "南蛮入侵",
  ["armor__qunxiang"] = "南蛮入侵",
  ["offensive_horse__qunxiang"] = "南蛮入侵",
  ["defensive_horse__qunxiang"] = "南蛮入侵",
  ["treasure__qunxiang"] = "南蛮入侵",
  [":weapon__qunxiang"] = "这是一张“群象”武器。",
  [":armor__qunxiang"] = "这是一张“群象”防具。",
  [":offensive_horse__qunxiang"] = "这是一张“群象”进攻坐骑。",
  [":defensive_horse__qunxiang"] = "这是一张“群象”防御坐骑。",
  [":treasure__qunxiang"] = "这是一张“群象”宝物。",
}

return extension
