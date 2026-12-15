
local extension = Package:new("tenyear_mini_standard")
extension.extensionName = "tenyear_mini"

Fk:loadTranslationTable{
  ["tenyear_mini_standard"] = "新服小程序·标准包",
  ["ty_m"] = "新服小程序",
}

extension:loadSkillSkelsByPath("./packages/tenyear_mini/pkg/tenyear_mini_standard/skills")

General:new(extension, "ty_m__caocao", "wei", 4):addSkills{ "ty_m__jianxiong" }
Fk:loadTranslationTable{
  ["ty_m__caocao"] = "曹操",
  ["#ty_m__caocao"] = "魏武帝",
  --["illustrator:ty_m__caocao"] = "",

  ["~ty_m__caocao"] = "",
}

General:new(extension, "ty_m__simayi", "wei", 3):addSkills{ "ty_m__fankui", "ty_m__guicai" }
Fk:loadTranslationTable{
  ["ty_m__simayi"] = "司马懿",
  ["#ty_m__simayi"] = "狼顾之鬼",
  --["illustrator:ty_m__simayi"] = "",

  ["~ty_m__simayi"] = "",
}

General:new(extension, "ty_m__xiahoudun", "wei", 4):addSkills{ "ty_m__ganglie", "ex__qingjian" }
Fk:loadTranslationTable{
  ["ty_m__xiahoudun"] = "夏侯惇",
  ["#ty_m__xiahoudun"] = "独眼的罗刹",
  --["illustrator:ty_m__xiahoudun"] = "",

  ["~ty_m__xiahoudun"] = "",
}

General:new(extension, "ty_m__xuchu", "wei", 4):addSkills{ "ty_m__luoyi" }
Fk:loadTranslationTable{
  ["ty_m__xuchu"] = "许褚",
  ["#ty_m__xuchu"] = "虎痴",
  --["illustrator:ty_m__xuchu"] = "",

  ["~ty_m__xuchu"] = "",
}

General:new(extension, "ty_m__zhenji", "wei", 3, 3, General.Female):addSkills{ "ty_m__luoshen", "qingguo" }
Fk:loadTranslationTable{
  ["ty_m__zhenji"] = "甄姬",
  ["#ty_m__zhenji"] = "薄幸的美人",
  --["illustrator:ty_m__zhenji"] = "",

  ["$qingguo_ty_m__zhenji1"] = "",
  ["$qingguo_ty_m__zhenji2"] = "",
  ["~ty_m__zhenji"] = "",
}

General:new(extension, "ty_m__liubei", "shu", 4):addSkills{ "ty_m__rende" }
Fk:loadTranslationTable{
  ["ty_m__liubei"] = "刘备",
  ["#ty_m__liubei"] = "乱世的枭雄",
  --["illustrator:ty_m__liubei"] = "",

  ["~ty_m__liubei"] = "",
}

General:new(extension, "ty_m__guanyu", "shu", 4):addSkills{ "ex__wusheng", "ty_m__yijue" }
Fk:loadTranslationTable{
  ["ty_m__guanyu"] = "关羽",
  ["#ty_m__guanyu"] = "美髯公",
  --["illustrator:ty_m__guanyu"] = "",

  ["~ty_m__guanyu"] = "",
}

General:new(extension, "ty_m__zhugeliang", "shu", 3):addSkills{ "ty_m__guanxing", "kongcheng" }
Fk:loadTranslationTable{
  ["ty_m__zhugeliang"] = "诸葛亮",
  ["#ty_m__zhugeliang"] = "迟暮的丞相",
	--["illustrator:ty_m__zhugeliang"] = "",

  ["$kongcheng_ty_m__zhugeliang1"] = "",
  ["$kongcheng_ty_m__zhugeliang2"] = "",
  ["~ty_m__zhugeliang"] = "",
}

General:new(extension, "ty_m__zhaoyun", "shu", 4):addSkills{ "longdan", "ty_m__yajiao" }
Fk:loadTranslationTable{
  ["ty_m__zhaoyun"] = "赵云",
  ["#ty_m__zhaoyun"] = "虎威将军",
	--["illustrator:ty_m__zhaoyun"] = "",

  ["$longdan_ty_m__zhaoyun1"] = "",
  ["$longdan_ty_m__zhaoyun2"] = "",
  ["~ty_m__zhaoyun"] = "",
}

General:new(extension, "ty_m__machao", "shu", 4):addSkills{ "mashu", "ty_m__tieji" }
Fk:loadTranslationTable{
  ["ty_m__machao"] = "马超",
  ["#ty_m__machao"] = "一骑当千",
	--["illustrator:ty_m__machao"] = "",

  ["~ty_m__machao"] = "",
}

General:new(extension, "ty_m__huangyueying", "shu", 3, 3, General.Female):addSkills{ "ty_m__jizhi", "ty_m__qicai" }
Fk:loadTranslationTable{
  ["ty_m__huangyueying"] = "黄月英",
  ["#ty_m__huangyueying"] = "归隐的杰女",
  --["illustrator:ty_m__huangyueying"] = "",

  ["~ty_m__huangyueying"] = "",
}

General:new(extension, "ty_m__ganning", "wu", 4):addSkills{ "ty_m__qixi", "ty_m__fenwei" }
Fk:loadTranslationTable{
  ["ty_m__ganning"] = "甘宁",
  ["#ty_m__ganning"] = "锦帆游侠",
	--["illustrator:ty_m__ganning"] = "",

  ["~ty_m__ganning"] = "",
}

General:new(extension, "ty_m__lvmeng", "wu", 4):addSkills{ "ty_m__keji", "ty_m__qinxue" }
Fk:loadTranslationTable{
  ["ty_m__lvmeng"] = "吕蒙",
  ["#ty_m__lvmeng"] = "士别三日",
	--["illustrator:ty_m__lvmeng"] = "",

  ["$gongxin_ty_m__lvmeng1"] = "",
  ["$gongxin_ty_m__lvmeng2"] = "",
  ["~ty_m__lvmeng"] = "",
}

General:new(extension, "ty_m__zhouyu", "wu", 3):addSkills{ "ty_m__yingzi", "ty_m__fanjian" }
Fk:loadTranslationTable{
  ["ty_m__zhouyu"] = "周瑜",
  ["#ty_m__zhouyu"] = "大都督",
	--["illustrator:ty_m__zhouyu"] = "",

  ["~ty_m__zhouyu"] = "",
}

General:new(extension, "ty_m__daqiao", "wu", 3, 3, General.Female):addSkills{ "ex__guose", "ty_m__liuli" }
Fk:loadTranslationTable{
  ["ty_m__daqiao"] = "大乔",
  ["#ty_m__daqiao"] = "矜持之花",
	--["illustrator:ty_m__daqiao"] = "",

  ["$ex__guose_ty_m__daqiao1"] = "",
  ["$ex__guose_ty_m__daqiao2"] = "",
  ["~ty_m__daqiao"] = "",
}

General:new(extension, "ty_m__luxun", "wu", 3):addSkills{ "ty_m__qianxun", "ty_m__lianying" }
Fk:loadTranslationTable{
  ["ty_m__luxun"] = "陆逊",
  ["#ty_m__luxun"] = "儒生雄才",
	--["illustrator:ty_m__luxun"] = "",

  ["~ty_m__luxun"] = "",
}

General:new(extension, "ty_m__huatuo", "qun", 3):addSkills{ "ty_m__jijiu", "ty_m__qingnang" }
Fk:loadTranslationTable{
  ["ty_m__huatuo"] = "华佗",
  ["#ty_m__huatuo"] = "神医",
  --["illustrator:ty_m__huatuo"] = "",

  ["~ty_m__huatuo"] = "",
}

General:new(extension, "ty_m__diaochan", "qun", 3, 3, General.Female):addSkills{ "ty_m__lijian", "ty_m__biyue" }
Fk:loadTranslationTable{
  ["ty_m__diaochan"] = "貂蝉",
  ["#ty_m__diaochan"] = "绝世的舞姬",
  --["illustrator:ty_m__diaochan"] = "",

  ["~ty_m__diaochan"] = "",
}

return extension
