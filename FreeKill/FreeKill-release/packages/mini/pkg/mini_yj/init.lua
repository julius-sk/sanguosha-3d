local extension = Package("mini_yj")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_yj/skills")

Fk:loadTranslationTable{
  ["mini_yj"] = "小程序-一将",
}

General:new(extension, "mini__caozhi", "wei", 3):addSkills { "mini__luoying", "mini__jiushi" }
Fk:loadTranslationTable{
  ["mini__caozhi"] = "曹植",
  ["#mini__caozhi"] = "八斗之才",
  ["illustrator:mini__caozhi"] = "琛·美弟奇",

  ["~mini__caozhi"] = "本是同根生，相煎何太急。",
}

General:new(extension, "mini__xushu", "shu", 3):addSkills { "mini__wuyan", "mini__jujian" }
Fk:loadTranslationTable{
  ["mini__xushu"] = "徐庶",
  ["#mini__xushu"] = "忠孝的侠士",
  ["illustrator:mini__xushu"] = "兴游",

  ["~mini__xushu"] = "曹营无知己，夜夜思故人。",
}

General:new(extension, "mini__wuguotai", "wu", 3, 3, General.Female):addSkills { "mini__ganlu", "buyi" }
Fk:loadTranslationTable{
  ["mini__wuguotai"] = "吴国太",
  ["#mini__wuguotai"] = "武烈皇后",
  ["illustrator:mini__wuguotai"] = "zoo",
}

General:new(extension, "mini__caochong", "wei", 3):addSkills { "chengxiang", "mini__renxin" }
Fk:loadTranslationTable{
  ["mini__caochong"] = "曹冲",
  ["#mini__caochong"] = "仁爱的神童",
}

General:new(extension, "mini__jianyong", "shu", 3):addSkills { "m_ex__qiaoshui", "mini__zongshij" }
Fk:loadTranslationTable{
  ["mini__jianyong"] = "简雍",
  ["#mini__jianyong"] = "悠游风议",
  ["illustrator:mini__jianyong"] = "Sky",
}

General:new(extension, "mini__yufan", "wu", 3):addSkills { "zongxuan", "mini__zhiyan" }
Fk:loadTranslationTable{
  ["mini__yufan"] = "虞翻",
  ["#mini__yufan"] = "狂直之士",
  ["illustrator:mini__yufan"] = "鬼画府",

  ["$zongxuan_mini__yufan1"] = "夫诸子百家之经典，吾皆熟于心。",
  ["$zongxuan_mini__yufan2"] = "所谓天机玄妙，不过如此耳。",
  ["~mini__yufan"] = "吾狂言无状，终自取灾殃。",
}

General:new(extension, "mini__jvshou", "qun", 3):addSkills { "mini__jianying", "mini__shibei" }
Fk:loadTranslationTable{
  ["mini__jvshou"] = "沮授",
  ["#mini__jvshou"] = "监军谋国",
  ["illustrator:mini__jvshou"] = "M云涯", -- 一心向袁

  ["~mini__jvshou"] = "岂能降篡汉贼！",
}

General:new(extension, "mini__caoxiu", "wei", 4):addSkills { "qianju", "mini__qingxi" }
Fk:loadTranslationTable{
  ["mini__caoxiu"] = "曹休",
  ["#mini__caoxiu"] = "千里骐骥",
}

General:new(extension, "mini__quancong", "wu", 4):addSkills { "mini__yaoming" }
Fk:loadTranslationTable{
  ["mini__quancong"] = "全琮",
  ["#mini__quancong"] = "慕势耀族",
  ["illustrator:mini__quancong"] = "NOVART",

  ["~mini__quancong"] = "儿啊，好好报答吴王知遇之恩……",
}

General:new(extension, "mini__gongsunyuan", "qun", 4):addSkills { "mini__huaiyi" }
Fk:loadTranslationTable{
  ["mini__gongsunyuan"] = "公孙渊",
  ["#mini__gongsunyuan"] = "狡徒悬海",
  ["illustrator:mini__gongsunyuan"] = "瞌睡一休",
}

General:new(extension, "mini__sundeng", "wu", 4):addSkills { "mini__kuangbi" }
Fk:loadTranslationTable{
  ["mini__sundeng"] = "孙登",
  ["#mini__sundeng"] = "才高德茂",
  ["illustrator:mini__sundeng"] = "光域",
}

General:new(extension, "mini__xushi", "wu", 3, 3, General.Female):addSkills { "mini__wengua", "mini__fuzhu" }
Fk:loadTranslationTable{
  ["mini__xushi"] = "徐氏",
  ["#mini__xushi"] = "节义双全",
}

General:new(extension, "mini_ex__caozhang", "wei", 4):addSkills { "mini_ex__jiangchi" }
Fk:loadTranslationTable{
  ["mini_ex__caozhang"] = "界曹彰",
  ["#mini_ex__caozhang"] = "黄须儿",
  ["illustrator:mini_ex__caozhang"] = "黑夜",

  ["~mini_ex__caozhang"] = "你我向来手足情深，为何……",
}

General:new(extension, "mini_ex__liubiao", "qun", 3):addSkills { "mini_ex__zishou", "mini_ex__zongshi" }
Fk:loadTranslationTable{
  ["mini_ex__liubiao"] = "界刘表",
  ["#mini_ex__liubiao"] = "跨蹈汉南",
  --["illustrator:mini_ex__liubiao"] = "",

  ["~mini_ex__liubiao"] = "",
}

General:new(extension, "mini_ex__sunluban", "wu", 3, 3, General.Female):addSkills { "mini_ex__zenhui", "mini_ex__jiaojin" }
Fk:loadTranslationTable{
  ["mini_ex__sunluban"] = "界孙鲁班",
  ["#mini_ex__sunluban"] = "敕幽明",
  --["illustrator:mini_ex__sunluban"] = "",

  ["~mini_ex__sunluban"] = "此为君不明之意，与本公主何干？",
}

General:new(extension, "mini_ex__caifuren", "qun", 3, 3, General.Female):addSkills { "mini_ex__qieting", "mini_ex__xianzhou" }
Fk:loadTranslationTable{
  ["mini_ex__caifuren"] = "界蔡夫人",
  ["#mini_ex__caifuren"] = "襄江的蒲苇",
  ["illustrator:mini_ex__caifuren"] = "橙子Z君",

  ["~mini_ex__caifuren"] = "素闻曹贼奸诈，不该利迷心窍啊。",
}

return extension
