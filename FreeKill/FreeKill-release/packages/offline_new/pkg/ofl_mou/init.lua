local extension = Package:new("ofl_mougong")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/ofl_mou/skills")

Fk:loadTranslationTable{
  ["ofl_mougong"] = "线下-谋攻篇",
  ["ofl_mou"] = "线下谋攻篇",

  ["oflMemorialize"] = "获得另一名满足条件的角色的武将牌上除主公技外的所有技能，然后你失去原武将牌上的所有技能。不能追思已被追思过的角色。",
}

General:new(extension, "ofl_mou__yuanshao", "qun", 4):addSkills { "ofl_mou__luanji", "ofl_mou__xueyi" }
Fk:loadTranslationTable{
  ["ofl_mou__yuanshao"] = "谋袁绍",
  ["#ofl_mou__yuanshao"] = "高贵的名门",
  ["illustrator:ofl_mou__yuanshao"] = "荧光笔",

  ["~ofl_mou__yuanshao"] = "天命竟最终站在了……他那边……",
}

General:new(extension, "ofl_mou__jiangwei", "shu", 4):addSkills { "ofl_mou__tiaoxin", "ofl_mou__zhiji" }
Fk:loadTranslationTable{
  ["ofl_mou__jiangwei"] = "谋姜维",
  ["#ofl_mou__jiangwei"] = "见危授命",
  ["illustrator:ofl_mou__jiangwei"] = "凝聚永恒",

  ["~ofl_mou__jiangwei"] = "这八阵天机，我也难以看破……",
}

General:new(extension, "ofl_mou__sunshangxiang", "shu", 4, 4, General.Female):addSkills {
  "ofl_mou__jieyin", "ofl_mou__liangzhu", "mou__xiaoji" }
Fk:loadTranslationTable{
  ["ofl_mou__sunshangxiang"] = "谋孙尚香",
  ["#ofl_mou__sunshangxiang"] = "骄豪明俏",
  ["illustrator:ofl_mou__sunshangxiang"] = "光域",

  ["$mou__xiaoji_ofl_mou__sunshangxiang1"] = "本小姐自幼弓马娴熟，百兵皆通！",
  ["$mou__xiaoji_ofl_mou__sunshangxiang2"] = "刀枪剑戟，皆不过寻常之兵，有何惧哉？",
  ["~ofl_mou__sunshangxiang"] = "今夫君已亡，复能……独生乎！",
}

General:new(extension, "ofl_mou__zhaoyun", "shu", 4):addSkills { "ofl_mou__longdan", "mou__jizhu" }
Fk:loadTranslationTable{
  ["ofl_mou__zhaoyun"] = "谋赵云",
  ["#ofl_mou__zhaoyun"] = "七进七出",
  ["illustrator:ofl_mou__zhaoyun"] = "M云涯",

  ["$mou__jizhu_ofl_mou__zhaoyun1"] = "七进七出岂惜死，唯护幼主报君恩！",
  ["$mou__jizhu_ofl_mou__zhaoyun2"] = "不图功略盖天地，愿以义勇冠三军。",
  ["$mou__jizhu_ofl_mou__zhaoyun3"] = "一腔忠勇匡时难，勇熄狼烟汉祚兴。",
  ["~ofl_mou__zhaoyun"] = "汉室兴衰浮沉事，犹待末将来生行。",
}

General:new(extension, "ofl_mou__yujin", "wei", 4):addSkills { "mou__xiayuan", "ofl_mou__jieyue" }
Fk:loadTranslationTable{
  ["ofl_mou__yujin"] = "谋于禁",
  ["#ofl_mou__yujin"] = "威严毅重",
  ["illustrator:ofl_mou__yujin"] = "7点Game",

  ["$mou__xiayuan_ofl_mou__yujin1"] = "粮草已足，必可大破蜀军！",
  ["$mou__xiayuan_ofl_mou__yujin2"] = "战事吃紧，援军速往前线！",
  ["~ofl_mou__yujin"] = "降以保军士，却污此身名……",
}

General:new(extension, "ofl_mou__pangtong", "shu", 3):addSkills { "ofl_mou__lianhuan", "niepan" }
Fk:loadTranslationTable{
  ["ofl_mou__pangtong"] = "谋庞统",
  ["#ofl_mou__pangtong"] = "凤雏",
  ["illustrator:ofl_mou__pangtong"] = "鬼画府",

  ["$niepan_ofl_mou__pangtong1"] = "雏凤展翼，风尘翕张！",
  ["$niepan_ofl_mou__pangtong2"] = "吾胸中之志，岂可终亡于此！",
  ["~ofl_mou__pangtong"] = "抱负未展，命数先至……",
}

General:new(extension, "ofl_mou__ganning", "wu", 4):addSkills { "ofl_mou__qixi", "ofl_mou__fenwei" }
Fk:loadTranslationTable{
  ["ofl_mou__ganning"] = "谋甘宁",
  ["#ofl_mou__ganning"] = "兴王定霸",
  ["illustrator:ofl_mou__ganning"] = "铁杵",

  ["~ofl_mou__ganning"] = "折冲御侮半生世，忽忆当年锦帆时……",
}

--法正

General:new(extension, "ofl_mou__sunquan", "wu", 4):addSkills { "ofl_mou__zhiheng", "ofl_mou__tongye", "ofl_mou__jiuyuan" }
Fk:loadTranslationTable{
  ["ofl_mou__sunquan"] = "谋孙权",
  ["#ofl_mou__sunquan"] = "江东大帝",
  ["illustrator:ofl_mou__sunquan"] = "陈层",

  ["~ofl_mou__sunquan"] = "天下一统，吾终不可得乎……",
}

General:new(extension, "ofl_mou__daqiao", "wu", 3, 3, General.Female):addSkills { "ofl_mou__guose", "ofl_mou__liuli" }
Fk:loadTranslationTable{
  ["ofl_mou__daqiao"] = "谋大乔",
  ["#ofl_mou__daqiao"] = "国色芳华",
  ["illustrator:ofl_mou__daqiao"] = "凡果",

  ["~ofl_mou__daqiao"] = "瞻彼日月，悠悠我思……",
}

General:new(extension, "ofl_mou__caocao", "wei", 4):addSkills { "ofl_mou__jianxiong", "mou__qingzheng", "mou__hujia" }
Fk:loadTranslationTable{
  ["ofl_mou__caocao"] = "谋曹操",
  ["#ofl_mou__caocao"] = "魏武大帝",
  ["illustrator:ofl_mou__caocao"] = "第七个桔子",

  ["$mou__qingzheng_ofl_mou__caocao1"] = "治国当行严法，可慑逆臣乱心！",
  ["$mou__qingzheng_ofl_mou__caocao2"] = "犯禁自当棒杀，岂因权贵宽宥！",
  ["$mou__hujia_ofl_mou__caocao1"] = "众将速归，护我退贼！",
  ["$mou__hujia_ofl_mou__caocao2"] = "亲征不可轻退，速诛眼前之贼！",
  ["~ofl_mou__caocao"] = "惜天不假年，未成夙愿……",
  ["!ofl_mou__caocao"] = "天下烽烟起逐鹿，吾代弱主扫六合！",
}

General:new(extension, "ofl_mou__liubei", "shu", 4):addSkills { "ofl_mou__rende", "ofl_mou__zhangwu", "mou__jijiang" }
Fk:loadTranslationTable{
  ["ofl_mou__liubei"] = "谋刘备",
  ["#ofl_mou__liubei"] = "雄才盖世",
  ["illustrator:ofl_mou__liubei"] = "无鳏",

  ["$mou__jijiang_ofl_mou__liubei1"] = "诸位将军，可愿与我共匡汉室？",
  ["$mou__jijiang_ofl_mou__liubei2"] = "汉家国祚，百姓攸业，皆系诸位将军！",
  ["~ofl_mou__liubei"] = "朕躬德薄，望吾儿切勿效之……",
}

General:new(extension, "ofl_mou__menghuo", "shu", 4):addSkills { "ofl_mou__huoshou", "ofl_mou__zaiqi" }
Fk:loadTranslationTable{
  ["ofl_mou__menghuo"] = "谋孟获",
  ["#ofl_mou__menghuo"] = "南蛮王",
  ["illustrator:ofl_mou__menghuo"] = "石琨",

  ["~ofl_mou__menghuo"] = "南中子弟，有死无降！",
}

General:new(extension, "ofl_mou__wolong", "shu", 3):addSkills { "ofl_mou__huoji", "ofl_mou__kanpo" }
Fk:loadTranslationTable{
  ["ofl_mou__wolong"] = "谋卧龙诸葛亮",
  ["#ofl_mou__wolong"] = "忠武侯",
	["illustrator:ofl_mou__wolong"] = "鬼画府",

  ["~ofl_mou__wolong"] = "亮……定展开济之志，报君三顾之恩……",
}

local zhugeliang = General:new(extension, "ofl_mou__zhugeliang", "shu", 3)
zhugeliang.hidden = true
zhugeliang:addSkills { "ofl_mou__guanxing", "ofl_mou__kongcheng" }
Fk:loadTranslationTable{
  ["ofl_mou__zhugeliang"] = "谋诸葛亮",

  ["~ofl_mou__zhugeliang"] = "咳咳，犹动北伐之怀，尚思还都之念……",
}

General:new(extension, "ofl_mou__xiaoqiao", "wu", 3, 3, General.Female):addSkills { "ofl_mou__tianxiang", "ofl_mou__hongyan" }
Fk:loadTranslationTable{
  ["ofl_mou__xiaoqiao"] = "谋小乔",
  ["#ofl_mou__xiaoqiao"] = "矫情之花",
  ["illustrator:ofl_mou__xiaoqiao"] = "黯荧岛",

  ["~ofl_mou__xiaoqiao"] = "红颜易逝，天香难湮……",
}

General:new(extension, "ofl_mou__yangwan", "qun", 3, 3, General.Female):addSkills { "ofl_mou__mingxuan", "xianchou" }
Fk:loadTranslationTable{
  ["ofl_mou__yangwan"] = "谋杨婉",
  ["#ofl_mou__yangwan"] = "迷计惑心",
  --["illustrator:ofl_mou__yangwan"] = "",

  ["~ofl_mou__yangwan"] = "",
}

General:new(extension, "ofl_mou__huangyueying", "shu", 3, 3, General.Female):addSkills { "ofl_mou__jizhi", "ofl_mou__qicai" }
Fk:loadTranslationTable{
  ["ofl_mou__huangyueying"] = "谋黄月英",
  ["#ofl_mou__huangyueying"] = "足智多谋",
  ["illustrator:ofl_mou__huangyueying"] = "光域",

  ["~ofl_mou__huangyueying"] = "夫君尽忠节，妾身亦如是……",
}

General:new(extension, "ofl_mou__guanyu", "shu", 4):addSkills { "ofl_mou__wusheng", "ofl_mou__yijue" }
Fk:loadTranslationTable{
  ["ofl_mou__guanyu"] = "谋关羽",
  ["#ofl_mou__guanyu"] = "关圣帝君",
  ["illustrator:ofl_mou__guanyu"] = "太玄工作室",

  ["~ofl_mou__guanyu"] = "一生忠义，唯愧妻儿……",
}

General:new(extension, "ofl_mou__xunyu", "wei", 3):addSkills { "ofl_mou__quhu", "mou__jieming" }
Fk:loadTranslationTable{
  ["ofl_mou__xunyu"] = "谋荀彧",
  ["#ofl_mou__xunyu"] = "王佐之才",
  ["illustrator:ofl_mou__xunyu"] = "君桓文化",

  ["$mou__jieming_ofl_mou__xunyu1"] = "积德累行，少长无悔。",
  ["$mou__jieming_ofl_mou__xunyu2"] = "怀忠念治，无碍纷扰。",
  ["~ofl_mou__xunyu"] = "沧海横流，玉石同碎。",
}

General:new(extension, "ofl_mou__gongsunzan", "qun", 4):addSkills { "ofl_mou__yicong", "ofl_mou__qiaomeng" }
Fk:loadTranslationTable{
  ["ofl_mou__gongsunzan"] = "谋公孙瓒",
  ["#ofl_mou__gongsunzan"] = "劲震幽土",
  ["illustrator:ofl_mou__gongsunzan"] = "XXX",

  ["~ofl_mou__gongsunzan"] = "援军……终究是来不了了……",
}

General:new(extension, "ofl_mou__jiaxu", "qun", 3):addSkills { "ofl_mou__wansha", "ofl_mou__luanwu", "ofl_mou__weimu" }
Fk:loadTranslationTable{
  ["ofl_mou__jiaxu"] = "谋贾诩",
  ["#ofl_mou__jiaxu"] = "计深似海",
  ["illustrator:ofl_mou__jiaxu"] = "时空立方",

  ["~ofl_mou__jiaxu"] = "你怎会逃出生天！",
}

General:new(extension, "ofl_mou__caopi", "wei", 3):addSkills { "ofl_mou__xingshang", "ofl_mou__fangzhu", "ofl_mou__songwei" }
Fk:loadTranslationTable{
  ["ofl_mou__caopi"] = "谋曹丕",
  ["#ofl_mou__caopi"] = "魏文帝",
  ["illustrator:ofl_mou__caopi"] = "蛋勒个蛋蛋蛋蛋蛋",

  ["~ofl_mou__caopi"] = "此战无功而返，我军锐气已失……",
  ["!ofl_mou__caopi"] = "昔始皇一统六国，朕平吴蜀何尝不可？",
}

return extension
