local extension = Package:new("minisp")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/minisp/skills")

Fk:loadTranslationTable{
  ["minisp"] = "小程序专属",
  ["mini_flower"] = "花",
}

General:new(extension, "liuling", "wei", 3):addSkills { "jiusong", "maotao", "bishi" }
Fk:loadTranslationTable{
  ["liuling"] = "刘伶",
  ["#liuling"] = "避世沈醉",
  ["illustrator:liuling"] = "铁杵",

  ["~liuling"] = "哈……呼……（醉后鼾声渐小的声音）",
}

General:new(extension, "wangrong", "wei", 3):addSkills { "jianlin", "sixiao" }
Fk:loadTranslationTable{
  ["wangrong"] = "王戎",
  ["#wangrong"] = "晦默危乱",
  ["illustrator:wangrong"] = "君桓文化",

  ["~wangrong"] = "自阮、嵇云亡，为世所羁，实有所叹。",
}

General:new(extension, "xiangxiu", "wei", 3):addSkills { "miaoxi", "sijiu" }
Fk:loadTranslationTable{
  ["xiangxiu"] = "向秀",
  ["#xiangxiu"] = "大畅玄风",
  ["illustrator:xiangxiu"] = "君桓文化",

  ["~xiangxiu"] = "无为民自化，丧我与物齐。",
}

General:new(extension, "mini__jikang", "wei", 3):addSkills { "jikai", "qingkuang", "yinyij" }
Fk:loadTranslationTable{
  ["mini__jikang"] = "嵇康",
  ["#mini__jikang"] = "广陵绝响",
  ["illustrator:mini__jikang"] = "君桓文化",

  ["~mini__jikang"] = "吾志趣非常，然辄而不遇，命也。",
}

General:new(extension, "mini__ruanji", "wei", 3):addSkills { "yonghuai", "mini__qiongtu" }
Fk:loadTranslationTable{
  ["mini__ruanji"] = "阮籍",
  ["#mini__ruanji"] = "命世大贤",
  ["illustrator:mini__ruanji"] = "匠人绘",

  ["~mini__ruanji"] = "时无英雄，使竖子成名！",
}

General:new(extension, "shantao", "wei", 3):addSkills { "jieshen", "qishi" }
Fk:loadTranslationTable{
  ["shantao"] = "山涛",

  ["~shantao"] = "绍儿业已成人，涛不负叔夜之托矣。",
}

General:new(extension, "ruanxian", "wei", 3):addSkills { "zhenglv", "hanyin", "cipi" }
Fk:loadTranslationTable{
  ["ruanxian"] = "阮咸",

  ["~ruanxian"] = "",
}

General:new(extension, "mini_flower__zhenji", "wei", 3, 3, General.Female):addSkills { "mini__yishuang", "mini__sanzui", "mini__fuyu" }
Fk:loadTranslationTable{
  ["mini_flower__zhenji"] = "花甄姬",
  --["#mini_flower__zhenji"] = "",
  ["cv:mini_flower__zhenji"] = "张芷溪",

  ["~mini_flower__zhenji"] = "风来花落尽，终未开至浓……",
}


return extension
