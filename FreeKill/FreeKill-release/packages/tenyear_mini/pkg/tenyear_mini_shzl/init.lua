
local extension = Package:new("tenyear_mini_shzl")
extension.extensionName = "tenyear_mini"

Fk:loadTranslationTable{
  ["tenyear_mini_shzl"] = "新服小程序·神话再临",
}

extension:loadSkillSkelsByPath("./packages/tenyear_mini/pkg/tenyear_mini_shzl/skills")

General:new(extension, "ty_m__xiahouyuan", "wei", 4):addSkills{ "ty_m__shensu", "shebian" }
Fk:loadTranslationTable{
  ["ty_m__xiahouyuan"] = "夏侯渊",
  ["#ty_m__xiahouyuan"] = "疾行的猎豹",
	--["illustrator:ty_m__xiahouyuan"] = "",

  ["~ty_m__xiahouyuan"] = "",
}

General:new(extension, "ty_m__weiyan", "shu", 4):addSkills { "ty_m__kuanggu", "ty_m__qimou" }
Fk:loadTranslationTable{
  ["ty_m__weiyan"] = "魏延",
  ["#ty_m__weiyan"] = "嗜血的独狼",
  --["illustrator:ty_m__weiyan"] = "",

  ["~ty_m__weiyan"] = "",
}

General:new(extension, "ty_m__xiaoqiao", "wu", 3, 3, General.Female):addSkills { "ol_ex__tianxiang", "ty_m__hongyan" }
Fk:loadTranslationTable{
  ["ty_m__xiaoqiao"] = "小乔",
  ["#ty_m__xiaoqiao"] = "矫情之花",
  --["illustrator:ty_m__xiaoqiao"] = "",

  ["~ty_m__xiaoqiao"] = "",
}

General:new(extension, "ty_m__zhangjiao", "qun", 3):addSkills{ "ol_ex__guidao", "ty_m__leiji" }
Fk:loadTranslationTable{
  ["ty_m__zhangjiao"] = "张角",
  ["#ty_m__zhangjiao"] = "天公将军",
	--["illustrator:ty_m__zhangjiao"] = "",

  ["~ty_m__zhangjiao"] = "",
}

General:new(extension, "ty_m__yuji", "qun", 3):addSkills{ "ty_m__guhuo" }
Fk:loadTranslationTable{
  ["ty_m__yuji"] = "于吉",
  ["#ty_m__yuji"] = "太平道人",
	--["illustrator:ty_m__yuji"] = "",

  ["~ty_m__yuji"] = "",
}

General:new(extension, "ty_m__dianwei", "wei", 5):addSkills{ "ty_m__qiangxi" }
Fk:loadTranslationTable{
  ["ty_m__dianwei"] = "典韦",
  ["#ty_m__dianwei"] = "古之恶来",
	--["illustrator:ty_m__dianwei"] = "",

  ["~ty_m__dianwei"] = "",
}

General:new(extension, "ty_m__wolong", "shu", 3):addSkills { "ty_m__bazhen", "ty_m__huoji", "m_ex__kanpo" }
Fk:loadTranslationTable{
  ["ty_m__wolong"] = "卧龙诸葛亮",
  ["#ty_m__wolong"] = "卧龙",
  --["illustrator:ty_m__wolong"] = "",

  ["~ty_m__wolong"] = "",
}

General:new(extension, "ty_m__pangtong", "shu", 3):addSkills { "ty_m__lianhuan", "ty_m__niepan" }
Fk:loadTranslationTable{
  ["ty_m__pangtong"] = "庞统",
  ["#ty_m__pangtong"] = "凤雏",
  --["illustrator:ty_m__pangtong"] = "",

  ["~ty_m__pangtong"] = "",
}

General:new(extension, "ty_m__taishici", "wu", 4):addSkills{ "ty_m__tianyi" }
Fk:loadTranslationTable{
  ["ty_m__taishici"] = "太史慈",
  ["#ty_m__taishici"] = "笃烈之士",
	--["illustrator:ty_m__taishici"] = "",

  ["~ty_m__taishici"] = "",
}

General:new(extension, "ty_m__pangde", "qun", 4):addSkills { "ty_m__jianchu", "mashu" }
Fk:loadTranslationTable{
  ["ty_m__pangde"] = "庞德",
  ["#ty_m__pangde"] = "周苛之节",
  --["illustrator:ty_m__pangde"] = "",

  ["~ty_m__pangde"] = "",
}

General:new(extension, "ty_m__yanliangwenchou", "qun", 4):addSkills { "ty_m__shuangxiong" }
Fk:loadTranslationTable{
  ["ty_m__yanliangwenchou"] = "颜良文丑",
  ["#ty_m__yanliangwenchou"] = "虎狼兄弟",
  --["illustrator:ty_m__yanliangwenchou"] = "",

  ["~ty_m__yanliangwenchou"] = "",
}

General:new(extension, "ty_m__yuanshao", "qun", 4):addSkills{ "luanji", "qingchao" }
Fk:loadTranslationTable{
  ["ty_m__yuanshao"] = "袁绍",
  ["#ty_m__yuanshao"] = "高贵的名门",
	--["illustrator:ty_m__yuanshao"] = "",

  ["~ty_m__yuanshao"] = "",
}

General:new(extension, "ty_m__xuhuang", "wei", 4):addSkills { "ol_ex__duanliang", "ty_m__jiezi" }
Fk:loadTranslationTable{
  ["ty_m__xuhuang"] = "徐晃",
  ["#ty_m__xuhuang"] = "周亚夫之风",
  --["illustrator:ty_m__xuhuang"] = "",

  ["~ty_m__xuhuang"] = "",
}

General:new(extension, "ty_m__caopi", "wei", 3):addSkills { "ty_m__xingshang", "ty_m__fangzhu" }
Fk:loadTranslationTable{
  ["ty_m__caopi"] = "曹丕",
  ["#ty_m__caopi"] = "霸业的继承者",
  --["illustrator:ty_m__caopi"] = "",

  ["~ty_m__caopi"] = "",
}

General:new(extension, "ty_m__menghuo", "shu", 4):addSkills { "huoshou", "ty_m__zaiqi" }
Fk:loadTranslationTable{
  ["ty_m__menghuo"] = "孟获",
  ["#ty_m__menghuo"] = "南蛮王",
  --["illustrator:ty_m__menghuo"] = "",

  ["~ty_m__menghuo"] = "",
}

General:new(extension, "ty_m__zhurong", "shu", 4, 4, General.Female):addSkills { "juxiang", "ty_m__lieren" }
Fk:loadTranslationTable{
  ["ty_m__zhurong"] = "祝融",
  ["#ty_m__zhurong"] = "野性的女王",
  --["illustrator:ty_m__zhurong"] = "",

  ["~ty_m__zhurong"] = "",
}

General:new(extension, "ty_m__sunjian", "wu", 5):addSkills { "ty_m__yinghun" }
Fk:loadTranslationTable{
  ["ty_m__sunjian"] = "孙坚",
  ["#ty_m__sunjian"] = "武烈帝",
  --["illustrator:ty_m__sunjian"] = "",

  ["~ty_m__sunjian"] = "",
}

General:new(extension, "ty_m__dongzhuo", "qun", 8):addSkills { "ty_m__jiuchi", "ty_m__roulin", "ty_m__benghuai" }
Fk:loadTranslationTable{
  ["ty_m__dongzhuo"] = "董卓",
  ["#ty_m__dongzhuo"] = "魔王",
  --["illustrator:ty_m__dongzhuo"] = "",

  ["~ty_m__dongzhuo"] = "",
}

General:new(extension, "ty_m__jiaxu", "qun", 3):addSkills { "ty_m__weimu", "ty_m__wansha", "ty_m__luanwu" }
Fk:loadTranslationTable{
  ["ty_m__jiaxu"] = "贾诩",
  ["#ty_m__jiaxu"] = "冷酷的毒士",
  --["illustrator:ty_m__jiaxu"] = "",

  ["~ty_m__jiaxu"] = "",
}

General:new(extension, "ty_m__zhanghe", "wei", 4):addSkills { "ty_m__qiaobian" }
Fk:loadTranslationTable{
  ["ty_m__zhanghe"] = "张郃",
  ["#ty_m__zhanghe"] = "料敌机先",
  --["illustrator:ty_m__zhanghe"] = "",

  ["~ty_m__zhanghe"] = "",
}

General:new(extension, "ty_m__dengai", "wei", 4):addSkills { "ty_m__tuntian", "ty_m__zaoxian" }
Fk:loadTranslationTable{
  ["ty_m__dengai"] = "邓艾",
  ["#ty_m__dengai"] = "矫然的壮士",
  --["illustrator:ty_m__dengai"] = "",

  ["~ty_m__dengai"] = "",
}

General:new(extension, "ty_m__jiangwei", "shu", 4):addSkills { "ty_m__tiaoxin", "ty_m__zhiji" }
Fk:loadTranslationTable{
  ["ty_m__jiangwei"] = "姜维",
  ["#ty_m__jiangwei"] = "龙的衣钵",
  --["illustrator:ty_m__jiangwei"] = "",

  ["~ty_m__jiangwei"] = "",
}

General:new(extension, "ty_m__liushan", "shu", 3):addSkills { "ty_m__fangquan", "ty_m__xiangle" }
Fk:loadTranslationTable{
  ["ty_m__liushan"] = "刘禅",
  ["#ty_m__liushan"] = "无为的真命主",
  --["illustrator:ty_m__liushan"] = "",

  ["~ty_m__liushan"] = "",
}

General:new(extension, "ty_m__sunce", "wu", 5):addSkills { "jiang", "ty_m__hunzi" }
Fk:loadTranslationTable{
  ["ty_m__sunce"] = "孙策",
  ["#ty_m__sunce"] = "江东的小霸王",
  --["illustrator:ty_m__sunce"] = "",

  ["~ty_m__sunce"] = "",
}

General:new(extension, "ty_m__zhangzhaozhanghong", "wu", 3):addSkills { "ty_m__zhijian", "ty_m__guzheng" }
Fk:loadTranslationTable{
  ["ty_m__zhangzhaozhanghong"] = "张昭张纮",
  ["#ty_m__zhangzhaozhanghong"] = "经天纬地",
  --["illustrator:ty_m__zhangzhaozhanghong"] = "",

  ["~ty_m__zhangzhaozhanghong"] = "",
}

General:new(extension, "ty_m__caiwenji", "qun", 3, 3, General.Female):addSkills { "ty_m__beige", "duanchang" }
Fk:loadTranslationTable{
  ["ty_m__caiwenji"] = "蔡文姬",
  ["#ty_m__caiwenji"] = "异乡的孤女",
  --["illustrator:ty_m__caiwenji"] = "",

  ["~ty_m__caiwenji"] = "",
}

General:new(extension, "ty_m__wangji", "wei", 3):addSkills { "ty_m__qizhi", "ty_m__jinqu" }
Fk:loadTranslationTable{
  ["ty_m__wangji"] = "王基",
  ["#ty_m__wangji"] = "经行合一",
  --["illustrator:ty_m__wangji"] = "",

  ["~ty_m__wangji"] = "",
}

General:new(extension, "ty_m__kuailiangkuaiyue", "wei", 3):addSkills { "jianxiang", "ty_m__shenshi" }
Fk:loadTranslationTable{
  ["ty_m__kuailiangkuaiyue"] = "蒯良蒯越",
  ["#ty_m__kuailiangkuaiyue"] = "雍论臼谋",
  --["illustrator:ty_m__kuailiangkuaiyue"] = "",

  ["~ty_m__kuailiangkuaiyue"] = "",
}

General:new(extension, "ty_m__yanyan", "shu", 4):addSkills { "ty_m__juzhan" }
Fk:loadTranslationTable{
  ["ty_m__yanyan"] = "严颜",
  ["#ty_m__yanyan"] = "断头将军",
  --["illustrator:ty_m__yanyan"] = "",

  ["~ty_m__yanyan"] = "",
}

General:new(extension, "ty_m__wangping", "shu", 4):addSkills { "ty_m__feijun", "ty_m__binglue" }
Fk:loadTranslationTable{
  ["ty_m__wangping"] = "王平",
  ["#ty_m__wangping"] = "兵谋以致用",
  --["illustrator:ty_m__wangping"] = "",

  ["~ty_m__wangping"] = "",
}

General:new(extension, "ty_m__sunliang", "wu", 4):addSkills { "ty_m__kuizhu", "ty_m__chezheng" }
Fk:loadTranslationTable{
  ["ty_m__sunliang"] = "孙亮",
  ["#ty_m__sunliang"] = "寒江枯水",
  --["illustrator:ty_m__sunliang"] = "",

  ["~ty_m__sunliang"] = "",
}

General:new(extension, "ty_m__luzhi", "qun", 4):addSkills { "mingren", "ty_m__zhenliang" }
Fk:loadTranslationTable{
  ["ty_m__luzhi"] = "卢植",
  ["#ty_m__luzhi"] = "国之桢干",
  --["illustrator:ty_m__luzhi"] = "",

  ["~ty_m__luzhi"] = "",
}

General:new(extension, "ty_m__guanqiujian", "wei", 4):addSkills { "ty_m__zhengrong", "ty_m__hongju" }
Fk:loadTranslationTable{
  ["ty_m__guanqiujian"] = "毌丘俭",
  ["#ty_m__guanqiujian"] = "镌功铭征荣",
  --["illustrator:ty_m__guanqiujian"] = "",

  ["~ty_m__guanqiujian"] = "",
}

General:new(extension, "ty_m__chendao", "shu", 4):addSkills { "ty_m__wangliec" }
Fk:loadTranslationTable{
  ["ty_m__chendao"] = "陈到",
  ["#ty_m__chendao"] = "白毦督",
  --["illustrator:ty_m__chendao"] = "",

  ["~ty_m__chendao"] = "",
}

General:new(extension, "ty_m__zhoufei", "wu", 3, 3, General.Female):addSkills { "ty_m__liangyin", "kongsheng" }
Fk:loadTranslationTable{
  ["ty_m__zhoufei"] = "周妃",
  ["#ty_m__zhoufei"] = "软玉温香",
  --["illustrator:ty_m__zhoufei"] = "",

  ["~ty_m__zhoufei"] = "",
}

General:new(extension, "ty_m__yuanshu", "qun", 4):addSkills { "ty_m__yongsi" }
Fk:loadTranslationTable{
  ["ty_m__yuanshu"] = "袁术",
  ["#ty_m__yuanshu"] = "仲家帝",
  --["illustrator:ty_m__yuanshu"] = "",

  ["~ty_m__yuanshu"] = "",
}

General:new(extension, "ty_m__godzhaoyun", "god", 2):addSkills { "ty_m__juejing", "ty_m__longhun" }
Fk:loadTranslationTable{
  ["ty_m__godzhaoyun"] = "神赵云",
  ["#ty_m__godzhaoyun"] = "神威如龙",
  --["illustrator:godzhaoyun"] = "",

  ["~ty_m__godzhaoyun"] = "",
}

General:new(extension, "ty_m__godliubei", "god", 6):addSkills { "ty__longnu", "ty_m__jieying" }
Fk:loadTranslationTable{
  ["ty_m__godliubei"] = "神刘备",
  ["#ty_m__godliubei"] = "誓守桃园义",
  --["illustrator:godliubei"] = "",

  ["~ty_m__godliubei"] = "",
}

return extension
