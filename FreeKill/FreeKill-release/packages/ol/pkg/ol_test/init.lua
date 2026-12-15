local extension = Package:new("ol_test")
extension.extensionName = "ol"

extension:loadSkillSkelsByPath("./packages/ol/pkg/ol_test/skills")

Fk:loadTranslationTable{
  ["ol_test"] = "OL-测试服",
}

General:new(extension, "dongtuna", "qun", 4):addSkills { "jianman" }
Fk:loadTranslationTable{
  ["dongtuna"] = "董荼那",
  ["#dongtuna"] = "铅刀拿云",
  ["designer:dongtuna"] = "大宝",
  ["illustrator:dongtuna"] = "monkey",

  ["~dongtuna"] = "孟获小儿，安敢杀我！",
}

General:new(extension, "budugen", "qun", 4):addSkills { "kouchao" }
Fk:loadTranslationTable{
  ["budugen"] = "步度根",
  ["#budugen"] = "秋城雁阵",

  ["~budugen"] = "",
}

General:new(extension, "ol__yangfeng", "qun", 4):addSkills { "jiawei", "qujia" }
Fk:loadTranslationTable{
  ["ol__yangfeng"] = "杨奉",
  --["#ol__yangfeng"] = "",

  ["~ol__yangfeng"] = "刘使君，我乃陛下亲随呀！",
}

General:new(extension, "ol__qiaoxuan", "qun", 4):addSkills { "tingji", "xuanliu" }
Fk:loadTranslationTable{
  ["ol__qiaoxuan"] = "桥玄",
  ["#ol__qiaoxuan"] = "秉文握武",

  ["~ol__qiaoxuan"] = "瞒小子，你可听到鹿鸣呦呦？",
}

General:new(extension, "ol__fanyufeng", "qun", 3, 3, General.Female):addSkills { "zhuoyue", "qiaowu" }
Fk:loadTranslationTable{
  ["ol__fanyufeng"] = "樊氏",
  --["#ol__fanyufeng"] = "",

  ["~ol__fanyufeng"] = "",
}

General:new(extension, "ol__zhengxuan", "qun", 3):addSkills { "shixing", "dejiao" }
Fk:loadTranslationTable{
  ["ol__zhengxuan"] = "郑玄",
  ["#ol__zhengxuan"] = "弘道传德",

  ["~ol__zhengxuan"] = "汝等，汝等当慎行，慎行啊……",
}

General:new(extension, "ol__sunlingluan", "wu", 3, 3, General.Female):addSkills { "xiansis", "ol__dieyin" }
Fk:loadTranslationTable{
  ["ol__sunlingluan"] = "孙翎鸾",
  --["#ol__sunlingluan"] = "",

  ["~ol__sunlingluan"] = "",
}

General:new(extension, "ol__gongsunkang", "qun", 4):addSkills { "luxing", "zhengjung" }
Fk:loadTranslationTable{
  ["ol__gongsunkang"] = "公孙康",
  --["#ol__gongsunkang"] = "",

  ["~ol__gongsunkang"] = "",
}

General:new(extension, "huangfugui", "qun", 4):addSkills { "fujingh", "ol__quxian" }
Fk:loadTranslationTable{
  ["huangfugui"] = "皇甫规",
  --["#huangfugui"] = "",

  ["~huangfugui"] = "嘿，你这小娃娃，别跑啊！",
}

General:new(extension, "ol__pangdegong", "qun", 3):addSkills { "ol__guanshi", "ol__yinyi" }
Fk:loadTranslationTable{
  ["ol__pangdegong"] = "庞德公",
  --["#ol__pangdegong"] = "",

  ["~ol__pangdegong"] = "",
}

return extension
