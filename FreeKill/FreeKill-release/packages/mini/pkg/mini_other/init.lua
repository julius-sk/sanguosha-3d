local extension = Package:new("mini_other")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_other/skills")

Fk:loadTranslationTable{
  ["mini_other"] = "小程序-其他",
}

General:new(extension, "nailong", "qun", 4):addSkills { "mini__dunshi", "mini__tanchi" }
Fk:loadTranslationTable{
  ["nailong"] = "奶龙",
  ["#nailong"] = "圆润的吃货",
  ["illustrator:nailong"] = "S.I.",

  ["~nailong"] = "我是奶龙！我才是奶龙！",
}

General:new(extension, "natu_snake", "qun", 4):addSkills { "mini__genggeng", "mini__tanpai" }
Fk:loadTranslationTable{
  ["natu_snake"] = "麻蛇",

  ["~natu_snake"] = "燃尽了……",
}

General:new(extension, "natu_eagle", "qun", 4):addSkills { "mini__duying", "mini__sheshi" }
Fk:loadTranslationTable{
  ["natu_eagle"] = "鹰酱",

  ["~natu_eagle"] = "不好！惹到硬茬子了……",
}

General:new(extension, "natu_john_bull", "qun", 4):addSkills { "mini__jiaoshi", "mini__yuli" }
Fk:loadTranslationTable{
  ["natu_john_bull"] = "约翰牛",

  ["~natu_john_bull"] = "搅的水儿浑，大家好摸鱼。",
}

General:new(extension, "natu_camel", "qun", 4):addSkills { "mini__goude", "mini__dahu" }
Fk:loadTranslationTable{
  ["natu_camel"] = "骆驼",

  ["~natu_camel"] = "买不来的是梦想……",
}

General:new(extension, "natu_hans_cat", "qun", 4):addSkills { "mini__kuangbiao", "mini__huamao" }
Fk:loadTranslationTable{
  ["natu_hans_cat"] = "汉斯猫",

  ["~natu_hans_cat"] = "我不可能输，我一定会赢……",
}

General:new(extension, "natu_gaul_rooster", "qun", 4):addSkills { "mini__yuanwei", "mini__yiyu" }
Fk:loadTranslationTable{
  ["natu_gaul_rooster"] = "高卢鸡",

  ["~natu_gaul_rooster"] = "我要加戏，我要加戏，喔喔喔喔。",
}

General:new(extension, "natu_hippo", "qun", 4):addSkills { "mini__gemen", "mini__rongxun" }
Fk:loadTranslationTable{
  ["natu_hippo"] = "河马",

  ["~natu_hippo"] = "好哥们，一辈子……",
}

General:new(extension, "natu_elephant", "qun", 4):addSkills { "mini__zigan" }
Fk:loadTranslationTable{
  ["natu_elephant"] = "白象",

  ["~natu_elephant"] = "不约，兔子我们不约，哈哈……",
}

General:new(extension, "emperor_hero", "qun", 4):addSkills { "mini__tianxing", "mini__jiguang" }
Fk:loadTranslationTable{
  ["emperor_hero"] = "帝皇铠甲",

  ["~emperor_hero"] = "正义的光，终会走出阴影。",
}

General:new(extension, "dragon_man", "qun", 4):addSkills { "mini__lieyan", "mini__shengteng", "mini__fengmo" }
Fk:loadTranslationTable{
  ["dragon_man"] = "炎龙铠甲",

  ["~dragon_man"] = "火焰，不会熄灭。",
}

General:new(extension, "chinese_test", "qun", 6):addSkills { "mini__yuedu", "mini__moxie", "mini__zuowen" }
Fk:loadTranslationTable{
  ["chinese_test"] = "语文阅卷人",
}

General:new(extension, "math_test", "qun", 6):addSkills { "mini__hanshu", "mini__jihe", "mini__jixian" }
Fk:loadTranslationTable{
  ["math_test"] = "数学压轴人",
}

General:new(extension, "art_test", "qun", 6):addSkills { "mini__dili", "mini__lishi", "mini__zhengzhi" }
Fk:loadTranslationTable{
  ["art_test"] = "文综命题组",
}

General:new(extension, "science_test", "qun", 6):addSkills { "mini__shengwu", "mini__huaxue", "mini__wuli" }
Fk:loadTranslationTable{
  ["science_test"] = "理综实验员",
}

return extension
