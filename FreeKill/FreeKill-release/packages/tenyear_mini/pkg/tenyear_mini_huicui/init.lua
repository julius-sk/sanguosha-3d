
local extension = Package:new("tenyear_mini_huicui")
extension.extensionName = "tenyear_mini"

Fk:loadTranslationTable{
  ["tenyear_mini_huicui"] = "新服小程序·群英荟萃",
  ["ty_m_sp"] = "新服小程序SP",
}

extension:loadSkillSkelsByPath("./packages/tenyear_mini/pkg/tenyear_mini_huicui/skills")

General:new(extension, "ty_m__duanwei", "qun", 4):addSkills { "ty_m__langmie" }
Fk:loadTranslationTable{
  ["ty_m__duanwei"] = "段煨",
  ["#ty_m__duanwei"] = "凉国之英",
  --["illustrator:ty_m__duanwei"] = "",

  ["~ty_m__duanwei"] = "",
}

General:new(extension, "ty_m__zhaozhong", "qun", 6):addSkills { "yangzhong", "ty_m__huangkong" }
Fk:loadTranslationTable{
  ["ty_m__zhaozhong"] = "赵忠",
  ["#ty_m__zhaozhong"] = "骄纵窃幸",
  --["illustrator:ty_m__zhaozhong"] = "",

  ["~ty_m__zhaozhong"] = "",
}

General:new(extension, "ty_m_sp__zhaoyun", "qun", 3):addSkills{ "longdan", "ty_m__chongzhen" }
Fk:loadTranslationTable{
  ["ty_m_sp__zhaoyun"] = "赵云",
  ["#ty_m_sp__zhaoyun"] = "白马先锋",
	--["illustrator:ty_m_sp__zhaoyun"] = "",

  ["$longdan_ty_m_sp__zhaoyun1"] = "",
  ["$longdan_ty_m_sp__zhaoyun2"] = "",
  ["~ty_m_sp__zhaoyun"] = "",
}

return extension
