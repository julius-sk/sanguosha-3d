local extension = Package:new("qgzx")
extension.extensionName = "offline_new"
extension.game_modes_whitelist = Util.DummyTable

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/mode_qgzx/skills")

Fk:loadTranslationTable{
  ["qgzx"] = "线下-驱鬼逐邪",
  ["ofl_qg"] = "驱鬼逐邪",
}

General:new(extension, "qg_chi", "qun", 3):addSkills { "guimei", "didong", "shanbeng" }
Fk:loadTranslationTable{
  ["qg_chi"] = "魑",
  ["#qg_chi"] = "据山为祸",
  ["illustrator:qg_chi"] = "游卡",
}

General:new(extension, "qg_mei", "qun", 3, 3, General.Female):addSkills { "guimei", "nos__enyuan", "beimingm" }
Fk:loadTranslationTable{
  ["qg_mei"] = "魅",
  ["#qg_mei"] = "幻惑众生",
  ["illustrator:qg_mei"] = "游卡",
}

General:new(extension, "qg_wang", "qun", 3):addSkills { "guimei", "luolei", "huilei" }
Fk:loadTranslationTable{
  ["qg_wang"] = "魍",
  ["#qg_wang"] = "荼毒四野",
  ["illustrator:qg_wang"] = "游卡",
}

General:new(extension, "qg_liang", "qun", 3, 3, General.Female):addSkills { "guimei", "guihuo", "mingbao" }
Fk:loadTranslationTable{
  ["qg_liang"] = "魉",
  ["#qg_liang"] = "草木成焚",
  ["illustrator:qg_liang"] = "游卡",
}

General:new(extension, "niutou", "qun", 5):addSkills { "ofl_qg__baolian", "manjia", "xiaoshou" }
Fk:loadTranslationTable{
  ["niutou"] = "牛头",
  ["#niutou"] = "催命夺元",
  ["illustrator:niutou"] = "游卡",
}

General:new(extension, "mamian", "qun", 4):addSkills { "ofl_qg__guiji", "fankui", "lianyu" }
Fk:loadTranslationTable{
  ["mamian"] = "马面",
  ["#mamian"] = "拘魂锁魄",
  ["illustrator:mamian"] = "游卡",
}

General:new(extension, "heiwuchang", "qun", 5):addSkills { "ofl_qg__guiji", "suoming", "ofl_qg__xixing" }
Fk:loadTranslationTable{
  ["heiwuchang"] = "黑无常",
  ["#heiwuchang"] = "天下太平",
  ["illustrator:heiwuchang"] = "游卡",
}

General:new(extension, "baiwuchang", "qun", 5):addSkills { "ofl_qg__baolian", "qiangzheng", "zuijiu" }
Fk:loadTranslationTable{
  ["baiwuchang"] = "白无常",
  ["#baiwuchang"] = "壹见发财",
  ["illustrator:baiwuchang"] = "游卡",
}

General:new(extension, "raksasi", "qun", 6, 6, General.Female):addSkills { "modao", "yushou", "moyan" }
Fk:loadTranslationTable{
  ["raksasi"] = "罗刹",
  ["#raksasi"] = "啖血吞身",
  ["illustrator:raksasi"] = "游卡",
}

General:new(extension, "yaksha", "qun", 6):addSkills { "modao", "mojian", "danshu" }
Fk:loadTranslationTable{
  ["yaksha"] = "夜叉",
  ["#yaksha"] = "吮骨吸髓",
  ["illustrator:yaksha"] = "游卡",
}

General:new(extension, "mengpo", "qun", 3, 3, General.Female):addSkills { "shiyou", "wanghunm", "wangshim" }
Fk:loadTranslationTable{
  ["mengpo"] = "孟婆",
  ["#mengpo"] = "忘川离断",
  ["illustrator:qg_liang"] = "卢琳",
}

General:new(extension, "qinguangwang", "qun", 4):addSkills { "panguan", "ofl_qg__juhun", "ofl_qg__wangxiang" }
Fk:loadTranslationTable{
  ["qinguangwang"] = "秦广王",
  ["#qinguangwang"] = "一殿阎王",
  ["illustrator:qinguangwang"] = "YanBai",
}

General:new(extension, "chujiangwang", "qun", 4):addSkills { "weimu", "ex__fankui", "bingfeng" }
Fk:loadTranslationTable{
  ["chujiangwang"] = "楚江王",
  ["#chujiangwang"] = "二殿阎王",
  ["illustrator:chujiangwang"] = "波子",

  ["$weimu_chujiangwang"] = "暗涌掩身，查无踪迹。",
  ["$ex__fankui_chujiangwang"] = "伤我，可是要有付出的！",
}

General:new(extension, "songdiwang", "qun", 4):addSkills { "heisheng", "shengfu", "nos__enyuan" }
Fk:loadTranslationTable{
  ["songdiwang"] = "宋帝王",
  ["#songdiwang"] = "三殿阎王",
  ["illustrator:songdiwang"] = "游卡",

  ["$nos__enyuan_songdiwang"] = "有恩有惠，有伤有报。",
}

General:new(extension, "wuguanwang", "qun", 4):addSkills { "ofl_qg__zhiwang", "gongzheng", "xuechi" }
Fk:loadTranslationTable{
  ["wuguanwang"] = "五官王",
  ["#wuguanwang"] = "四殿阎王",
  ["illustrator:wuguanwang"] = "凝聚永恒",
}

General:new(extension, "yanluowang", "qun", 4):addSkills { "tiemian", "zhadao", "zhuxin" }
Fk:loadTranslationTable{
  ["yanluowang"] = "阎罗王",
  ["#yanluowang"] = "五殿阎王",
  ["illustrator:yanluowang"] = "YanBai",
}

General:new(extension, "bianchengwang", "qun", 4):addSkills { "leizhou", "leifu", "leizhu" }
Fk:loadTranslationTable{
  ["bianchengwang"] = "卞城王",
  ["#bianchengwang"] = "六殿阎王",
  ["illustrator:bianchengwang"] = "alien",
}

General:new(extension, "taishanwang", "qun", 4):addSkills { "fudu", "kujiu", "renao" }
Fk:loadTranslationTable{
  ["taishanwang"] = "泰山王",
  ["#taishanwang"] = "七殿阎王",
  ["illustrator:taishanwang"] = "凝聚永恒",
}

General:new(extension, "dushiwang", "qun", 4):addSkills { "remen", "zhifen", "huoxing" }
Fk:loadTranslationTable{
  ["dushiwang"] = "都市王",
  ["#dushiwang"] = "八殿阎王",
  ["illustrator:dushiwang"] = "波子",
}

General:new(extension, "pingdengwang", "qun", 4):addSkills { "suozu", "abi", "pingdeng" }
Fk:loadTranslationTable{
  ["pingdengwang"] = "平等王",
  ["#pingdengwang"] = "九殿阎王",
  ["illustrator:pingdengwang"] = "小飞",
}

General:new(extension, "zhuanlunwang", "qun", 8):addSkills { "modao", "lunhui", "wangsheng", "ofl_qg__fanshi" }
Fk:loadTranslationTable{
  ["zhuanlunwang"] = "转轮王",
  ["#zhuanlunwang"] = "十殿阎王",
  ["illustrator:zhuanlunwang"] = "游卡",

  ["~zhuanlunwang"] = "你居然走到了最后……",
}

General:new(extension, "dizangwang", "qun", 8):addSkills { "bufo", "wuliang", "dayuand", "ofl_qg__diting" }
Fk:loadTranslationTable{
  ["dizangwang"] = "地藏王",
  ["#dizangwang"] = "度脱六道",
  ["illustrator:dizangwang"] = "李秀森",
}

General:new(extension, "ofl_qg__mengpo", "qun", 12, 12, General.Female):addSkills { "aotang", "ofl_qg__yunju", "ofl_qg2__guimei" }
Fk:loadTranslationTable{
  ["ofl_qg__mengpo"] = "孟婆",
  ["#ofl_qg__mengpo"] = "忘川离断",
  ["illustrator:ofl_qg__mengpo"] = "卢琳",
}

General:new(extension, "qg_baowei", "qun", 9):addSkills { "ofl_qg__yinsha", "ofl_qg__eli", "ofl_qg__guimei" }
Fk:loadTranslationTable{
  ["qg_baowei"] = "豹尾",
  ["#qg_baowei"] = "兽灵阴帅",
  ["illustrator:qg_baowei"] = "青学",
}

General:new(extension, "qg_niaozui", "qun", 9):addSkills { "ofl_qg__bingyi", "ofl_qg__suoxue", "ofl_qg__guimei" }
Fk:loadTranslationTable{
  ["qg_niaozui"] = "鸟嘴",
  ["#qg_niaozui"] = "鸟灵阴帅",
  ["illustrator:qg_niaozui"] = "石蝉",
}

General:new(extension, "qg_yusai", "qun", 12, 12, General.Female):addSkills { "ofl_qg__guixi", "ofl_qg__anchao", "ofl_qg__guimei" }
Fk:loadTranslationTable{
  ["qg_yusai"] = "鱼鳃",
  ["#qg_yusai"] = "鱼灵阴帅",
  ["illustrator:qg_yusai"] = "青岛君桓",
}

General:new(extension, "qg_huangfeng", "qun", 7):addSkills { "ofl_qg__duzhen", "ofl_qg__mingchong", "ofl_qg__guimei" }
Fk:loadTranslationTable{
  ["qg_huangfeng"] = "黄蜂",
  ["#qg_huangfeng"] = "虫灵阴帅",
  ["illustrator:qg_huangfeng"] = "炎艺",
}

General:new(extension, "heiwuchangbaiwuchang", "qun", 12):addSkills { "ofl_qg2__xixing", "taiping", "ofl_qg__qiangzheng", "mizui" }
Fk:loadTranslationTable{
  ["heiwuchangbaiwuchang"] = "黑无常白无常",
  ["#heiwuchangbaiwuchang"] = "追魂索命",
  ["illustrator:heiwuchangbaiwuchang"] = "君桓文化",
}

General:new(extension, "ofl_qg__niutoumamian", "qun", 12):addSkills { "ofl_qg__xiaoshou", "ofl_qg__manji", "ofl_qg__shiyu", "ofl_qg__guizhao" }
Fk:loadTranslationTable{
  ["ofl_qg__niutoumamian"] = "牛头马面",
  ["#ofl_qg__niutoumamian"] = "勾魂摄魄",
  ["illustrator:ofl_qg__niutoumamian"] = "君桓文化",
}

General:new(extension, "riyoushenyeyoushen", "qun", 10):addSkills { "zhoucha", "yezhong", "ofl_qg__huiyun", "duane" }
Fk:loadTranslationTable{
  ["riyoushenyeyoushen"] = "日游神夜游神",
  ["#riyoushenyeyoushen"] = "督恶察善",
  ["illustrator:riyoushenyeyoushen"] = "君桓文化",
}

General:new(extension, "guiwang", "qun", 30):addSkills { "ofl_qg__jizhou", "ofl_qg__danshi", "ofl_qg__chihu", "ofl_qg__tiemian" }
Fk:loadTranslationTable{
  ["guiwang"] = "鬼王",
  ["#guiwang"] = "六道鬼酋",
  ["illustrator:guiwang"] = "君桓文化",
}

General:new(extension, "ofl_qg__yanluowang", "qun", 18):addSkills { "ofl_qg__tiemian", "difu", "zhennu", "xingpan", "dianweiy", "xuanpan" }
Fk:loadTranslationTable{
  ["ofl_qg__yanluowang"] = "阎罗王",
  ["#ofl_qg__yanluowang"] = "地狱主宰",
  ["illustrator:ofl_qg__yanluowang"] = "青学",
}

return extension
