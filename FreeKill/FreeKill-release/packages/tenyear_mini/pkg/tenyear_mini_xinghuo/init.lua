
local extension = Package:new("tenyear_mini_xinghuo")
extension.extensionName = "tenyear_mini"

Fk:loadTranslationTable{
  ["tenyear_mini_xinghuo"] = "新服小程序·星火燎原",
}

extension:loadSkillSkelsByPath("./packages/tenyear_mini/pkg/tenyear_mini_xinghuo/skills")

General:new(extension, "ty_m__xingcai", "shu", 3, 3, General.Female):addSkills { "ty_m__qiangwu", "ty_m__shenxian" }
Fk:loadTranslationTable{
  ["ty_m__xingcai"] = "张星彩",
  ["#ty_m__xingcai"] = "敬哀皇后",

  ["~ty_m__xingcai"] = "",
}

General:new(extension, "ty_m__wuxian", "shu", 3, 3, General.Female):addSkills { "ty_m__fumian", "ty_m__daiyan" }
Fk:loadTranslationTable{
  ["ty_m__wuxian"] = "吴苋",
  ["#ty_m__wuxian"] = "穆皇后",

  ["~ty_m__wuxian"] = "",
}

General:new(extension, "ty_m__sundeng", "wu", 4):addSkills { "ty_m__kuangbi" }
Fk:loadTranslationTable{
  ["ty_m__sundeng"] = "孙登",
  ["#ty_m__sundeng"] = "才高德茂",
  --["illustrator:ty_m__sundeng"] = "",

  ["~ty_m__sundeng"] = "",
}

General:new(extension, "ty_m__buzhi", "wu", 4):addSkills { "ty_m__hongde", "ty_m__dingpan" }
Fk:loadTranslationTable{
  ["ty_m__buzhi"] = "步骘",
  ["#ty_m__buzhi"] = "积跬靖边",
  --["illustrator:ty_m__buzhi"] = "",

  ["~ty_m__buzhi"] = "",
}

General:new(extension, "ty_m__zhugedan", "wei", 4):addSkills { "ty_m__gongao", "ty_ex__juyi" }
Fk:loadTranslationTable{
  ["ty_m__zhugedan"] = "诸葛诞",
  ["#ty_m__zhugedan"] = "严毅威重",
  --["illustrator:ty_m__zhugedan"] = "",

  ["$benghuai_ty_m__zhugedan"] = "粮尽，援绝，天不佑我。",
  ["~ty_m__zhugedan"] = "大魏危矣，社稷危矣！",
}

General(extension, "ty_m__liuxie", "qun", 3):addSkills { "ty_m__tianming", "ty_m__mizhao" }
Fk:loadTranslationTable{
  ["ty_m__liuxie"] = "刘协",
  ["#ty_m__liuxie"] = "受困天子",
  --["illustrator:ty_m__liuxie"] = "",

  ["~ty_m__liuxie"] = "为什么，不把复兴汉室的权力交给我……",
}

General(extension, "ty_m__caojie", "qun", 3, 3, General.Female):addSkills { "ty_m__shouxi", "ty_m__huimin" }
Fk:loadTranslationTable{
  ["ty_m__caojie"] = "曹节",
  ["#ty_m__caojie"] = "献穆皇后",
  --["illustrator:ty_m__caojie"] = "",

  ["~ty_m__caojie"] = "皇天，必不祚尔！",
}

General:new(extension, "ty_m__dongyun", "shu", 3):addSkills { "ty_m__bingzheng", "sheyan" }
Fk:loadTranslationTable{
  ["ty_m__dongyun"] = "董允",
  ["#ty_m__dongyun"] = "骨鲠良相",
  --["illustrator:ty_m__dongyun"] = "",

  ["~ty_m__dongyun"] = "大汉，要亡于宦官之手了……",
}

General(extension, "ty_m__zhugejin", "wu", 3):addSkills { "huanshi", "ty_m__hongyuan", "mingzhe" }
Fk:loadTranslationTable{
  ["ty_m__zhugejin"] = "诸葛瑾",
  ["#ty_m__zhugejin"] = "联盟的维系者",
  --["illustrator:ty_m__zhugejin"] = "",

  ["~ty_m__zhugejin"] = "君臣不相负，来世复君臣。",
}

General:new(extension, "ty_m__yanjun", "wu", 3):addSkills { "ty_m__guanchao", "ty_m__xunxian" }
Fk:loadTranslationTable{
  ["ty_m__yanjun"] = "严畯",
  ["#ty_m__yanjun"] = "志存补益",
  --["illustrator:ty_m__yanjun"] = "",

  ["~ty_m__yanjun"] = "著作，还……没完成……",
}

General:new(extension, "ty_m__zhanglu", "qun", 3):addSkills { "ty_m__yishe", "ty_m__bushi", "midao" }
Fk:loadTranslationTable{
  ["ty_m__zhanglu"] = "张鲁",
  ["#ty_m__zhanglu"] = "政宽教惠",
  --["illustrator:ty_m__zhanglu"] = "",

  ["~ty_m__zhanglu"] = "",
}

General:new(extension, "ty_m__guanyinping", "shu", 3, 3, General.Female):addSkills { "ty_m__xuehen", "ty_m__huxiao", "ty_m__wuji" }
Fk:loadTranslationTable{
  ["ty_m__guanyinping"] = "关银屏",
  ["#ty_m__guanyinping"] = "武姬",
  --["illustrator:ty_m__guanyinping"] = "",

  ["~ty_m__guanyinping"] = "",
}

General:new(extension, "ty_m__zumao", "wu", 5):addSkills { "yinbing", "ty_m__juedi" }
Fk:loadTranslationTable{
  ["ty_m__zumao"] = "祖茂",
  ["#ty_m__zumao"] = "碧血染赤帻",
  --["illustrator:ty_m__zumao"] = "",

  ["~ty_m__zumao"] = "",
}

General:new(extension, "ty_m__xushi", "wu", 3, 3, General.Female):addSkills { "ty_m__wengua", "ty_m__fuzhu" }
Fk:loadTranslationTable{
  ["ty_m__xushi"] = "徐氏",
  ["#ty_m__xushi"] = "节义双全",
  --["illustrator:ty_m__xushi"] = "",

  ["~ty_m__xushi"] = "",
}

General:new(extension, "ty_m__lvqian", "wei", 4):addSkills { "ty_m__weilu", "ty_m__zengdao" }
Fk:loadTranslationTable{
  ["ty_m__lvqian"] = "吕虔",
  ["#ty_m__lvqian"] = "恩威并诸",
  --["illustrator:ty_m__lvqian"] = "",

  ["~ty_m__lvqian"] = "",
}

General:new(extension, "ty_m__zhangliang", "qun", 4):addSkills { "ty_m__jijun", "ty_m__fangtong" }
Fk:loadTranslationTable{
  ["ty_m__zhangliang"] = "张梁",
  ["#ty_m__zhangliang"] = "人公将军",
  --["illustrator:ty_m__zhangliang"] = "",

  ["~ty_m__zhangliang"] = "",
}

General:new(extension, "ty_m__tadun", "qun", 4):addSkills { "ty_m__luanzhan" }
Fk:loadTranslationTable{
  ["ty_m__tadun"] = "蹋顿",
  ["#ty_m__tadun"] = "北狄王",
  --["illustrator:ty_m__tadun"] = "",

  ["~ty_m__tadun"] = "",
}

General:new(extension, "ty_m__gongsunzan", "qun", 5):addSkills { "ty_m__qiaomeng", "yicong" }
Fk:loadTranslationTable{
  ["ty_m__gongsunzan"] = "公孙瓒",
  ["#ty_m__gongsunzan"] = "白马将军",
  --["illustrator:ty_m__gongsunzan"] = "",

  ["~ty_m__gongsunzan"] = "",
}

return extension
