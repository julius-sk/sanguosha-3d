-- SPDX-License-Identifier: GPL-3.0-or-later

local extension = Package:new("greed")
extension.extensionName = "sxrm"

extension:loadSkillSkelsByPath("./packages/sxrm/pkg/greed/skills")

Fk:loadTranslationTable{
  ["greed"] = "蚀心入魔·贪",
}

General:new(extension, "sx__lvbu", "evil", 5):addSkills { "wuyanl", "jumo", "qikuan", "shinie" }
Fk:loadTranslationTable{
  ["sx__lvbu"] = "吕布",
  ["#sx__lvbu"] = "口吞三世佛",
  ["illustrator:sx__lvbu"] = "小罗没想好",
}

General:new(extension, "sx2__lvbu", "wei", 5):addSkills { "lulu", "zezhu", "leixun" }
Fk:loadTranslationTable{
  ["sx2__lvbu"] = "吕布",
  ["#sx2__lvbu"] = "饥鹰饱虎",
  ["illustrator:sx2__lvbu"] = "小刀",
}

General:new(extension, "sx__diaochan", "qun", 3, 3, General.Female):addSkills { "mihui", "sizhi" }
Fk:loadTranslationTable{
  ["sx__diaochan"] = "貂蝉",
  ["#sx__diaochan"] = "受困仙子",
  ["illustrator:sx__diaochan"] = "曲夜雀",
}

General:new(extension, "sx__dingyuan", "qun", 4):addSkills { "jifu" }
Fk:loadTranslationTable{
  ["sx__dingyuan"] = "丁原",
  ["#sx__dingyuan"] = "虎子无犬父",
  ["illustrator:sx__dingyuan"] = "小刀",
}

General:new(extension, "sx__lisu", "qun", 3):addSkills { "huiduan", "shanyou" }
Fk:loadTranslationTable{
  ["sx__lisu"] = "李肃",
  ["#sx__lisu"] = "拨云见日",
  ["illustrator:sx__lisu"] = "小刀",
}

General:new(extension, "sx__chengong", "qun", 3):addSkills { "xiacec", "mangfu" }
Fk:loadTranslationTable{
  ["sx__chengong"] = "陈宫",
  ["#sx__chengong"] = "暴怒的军师",
  ["illustrator:sx__chengong"] = "张油菜",
}

General:new(extension, "chenguichendeng", "qun", 3):addSkills { "yuzhu", "qingsang" }
Fk:loadTranslationTable{
  ["chenguichendeng"] = "陈珪陈登",
  ["#chenguichendeng"] = "股掌戏虎",
  ["illustrator:chenguichendeng"] = "曲夜雀",
}

General:new(extension, "sx__lvlingqi", "qun", 4, 4, General.Female):addSkills { "jiayi", "sigul" }
Fk:loadTranslationTable{
  ["sx__lvlingqi"] = "吕玲绮",
  ["#sx__lvlingqi"] = "落花逐流",
  ["illustrator:sx__lvlingqi"] = "曲夜雀",
}

General:new(extension, "sx__yanfuren", "qun", 3, 3, General.Female):addSkills { "baocheng", "changzui" }
Fk:loadTranslationTable{
  ["sx__yanfuren"] = "严夫人",
  ["#sx__yanfuren"] = "醉生梦死",
  ["illustrator:sx__yanfuren"] = "曲夜雀",
}

return extension
