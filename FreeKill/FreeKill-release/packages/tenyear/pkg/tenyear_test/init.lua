local extension = Package:new("tenyear_test")
extension.extensionName = "tenyear"

extension:loadSkillSkelsByPath("./packages/tenyear/pkg/tenyear_test/skills")

Fk:loadTranslationTable{
  ["tenyear_test"] = "十周年-测试服",
}

General:new(extension, "ty__jiangwan", "shu", 4):addSkills { "fangzheng", "juzhen" }
Fk:loadTranslationTable{
  ["ty__jiangwan"] = "蒋琬",
  ["#ty__jiangwan"] = "社稷之器",

  ["~ty__jiangwan"] = "",
}

General:new(extension, "ty__zhangzhao", "wu", 4):addSkills { "zuozheng", "hongmin" }
Fk:loadTranslationTable{
  ["ty__zhangzhao"] = "张昭",
  ["#ty__zhangzhao"] = "威德翕赫",

  --["~ty__zhangzhao"] = "",
}

General:new(extension, "ty__qiaogong", "wu", 4):addSkills { "huaishu", "ty__yizhu" }
Fk:loadTranslationTable{
  ["ty__qiaogong"] = "桥公",
  ["#ty__qiaogong"] = "崧岳执柯",

  --["~ty__qiaogong"] = "",
}

General:new(extension, "ty__lvboshe", "qun", 8):addSkills { "shiyan", "kuijue" }
Fk:loadTranslationTable{
  ["ty__lvboshe"] = "吕伯奢",
  ["#ty__lvboshe"] = "恩罹横灾",

  --["~ty__lvboshe"] = "",
}

General:new(extension, "ty__luoxian", "shu", 5):addSkills { "xishi", "qingshou" }
Fk:loadTranslationTable{
  ["ty__luoxian"] = "罗宪",
  ["#ty__luoxian"] = "忠烈果毅",

  --["~ty__luoxian"] = "",
}

General:new(extension, "wangfurenl", "wu", 4, 4, General.Female):addSkills { "zaozen", "zhuiyiw" }
Fk:loadTranslationTable{
  ["wangfurenl"] = "王笙",
  ["#wangfurenl"] = "承嗣尊后",

  --["~wangfurenl"] = "",
}

General:new(extension, "liuzhen", "wei", 3):addSkills { "wujue", "zhengul" }
Fk:loadTranslationTable{
  ["liuzhen"] = "刘桢",
  ["#liuzhen"] = "妙绝时人",

  --["~liuzhen"] = "",
}

General:new(extension, "lixians", "shu", 4, 4, General.Female):addSkills { "chidai", "yijiel" }
Fk:loadTranslationTable{
  ["lixians"] = "李娴",
  ["#lixians"] = "义忠烈妇",

  --["~lixians"] = "",
}

General:new(extension, "ty__zhangzhongjing", "qun", 4):addSkills { "ty__binglun", "zuotang" }
Fk:loadTranslationTable{
  ["ty__zhangzhongjing"] = "张仲景",
  ["#ty__zhangzhongjing"] = "",

  --["~ty__zhangzhongjing"] = "",
}

General:new(extension, "ty__zhanghong", "wu", 4):addSkills { "bohua", "gonglve" }
Fk:loadTranslationTable{
  ["ty__zhanghong"] = "张纮",
  ["#ty__zhanghong"] = "文理意正",

  --["~ty__zhanghong"] = "",
}

General:new(extension, "ty__zhengxuan", "qun", 4):addSkills { "zhujing", "fujiao" }
Fk:loadTranslationTable{
  ["ty__zhengxuan"] = "郑玄",
  ["#ty__zhengxuan"] = "博世儒宗",

  --["~ty__zhengxuan"] = "",
}

Fk:loadTranslationTable{
  ["ty_ghostdom__dongzhuo"] = "冥董卓",--5/8
  --["#ty_ghostdom__dongzhuo"] = "",

  --["~ty_ghostdom__dongzhuo"] = "",
  ["gdongzhuo_a"] = "",
  [":gdongzhuo_a"] = "领域1，领域内的其他角色每回合首次造成伤害后，你可以获得其一张牌。",
  ["gdongzhuo_b"] = "",
  [":gdongzhuo_b"] = "你获得一名其他角色的牌后，若你获得其牌的类型："..
  "达到1，你可以视为对其使用一张【杀】；达到2，你可以视为对其使用任意一张伤害牌；达到3，你可以对其造成2点火焰伤害，然后重置此技能对其的计数。",
  ["gdongzhuo_c"] = "",
  [":gdongzhuo_c"] = "锁定技，你造成伤害后，回复等量体力值；你受到伤害后，减少两倍伤害值的体力上限。"..
  "每个回合结束时，若你体力值已满，你增加体力值点体力上限且领域+1，然后你获得领域内一名其他角色的一张牌。"..
  "（体力上限因此技能变化时，至少为1，至多为18）",
}

General:new(extension, "ty__yanliang", "qun", 5):addSkills { "xiaojue", "duyong" }
Fk:loadTranslationTable{
  ["ty__yanliang"] = "颜良",
  ["#ty__yanliang"] = "狭行狞虎",
  --["illustrator:ty__yanliang"] = "",

  ["~ty__yanliang"] = "",
}

General:new(extension, "ty__baoxin", "qun", 4):addSkills { "jumeng", "fuyib" }
Fk:loadTranslationTable{
  ["ty__baoxin"] = "鲍信",
  ["#ty__baoxin"] = "虞殡梁甫",
  --["illustrator:ty__baoxin"] = "",

  ["~ty__baoxin"] = "",
}

--General:new(extension, "ty__zhujic", "wu", 4):addSkills { "shizun", "ty__chengye" }
Fk:loadTranslationTable{
  ["ty__zhujic"] = "朱绩",
  --["#ty__zhujic"] = "",
  --["illustrator:ty__zhujic"] = "",

  ["~ty__zhujic"] = "",
  ["shizun"] = "事尊",
  [":shizun"] = "每回合限一次，其他角色使用基本或普通锦囊牌结算后，若此牌仅指定除你以外的角色为目标，你可以选择一项执行："..
  "1.弃置一张装备牌，令此牌额外结算一次；2.失去1点体力，你视为使用此牌；3.回复1点体力，令此牌目标视为对你使用此牌。",
}

--General:new(extension, "zhangti", "wu", 4):addSkills { "bianxiz", "funanz" }
Fk:loadTranslationTable{
  ["zhangti"] = "张悌",
  ["#zhangti"] = "拒避明节",
  --["illustrator:zhangti"] = "",

  ["~zhangti"] = "",
  ["bianxiz"] = "辨析",
  [":bianxiz"] = "每轮开始时，你可以观看牌堆顶7张牌并猜测此牌获得者，你本次观看的牌皆离开牌堆后，你摸猜测正确的牌数，若猜测的所有牌皆正确，"..
  "你的出【杀】次数永久+1且下个出牌阶段开始时你可发动此技能。",
  ["funanz"] = "赴难",
  [":funanz"] = "你于回合外使用牌时，可以令此牌无效并令一名角色下次摸牌数+2或-2。",
}

return extension
