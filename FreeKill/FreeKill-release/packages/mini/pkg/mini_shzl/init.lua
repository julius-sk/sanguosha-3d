local extension = Package("mini_shzl")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_shzl/skills")

Fk:loadTranslationTable{
  ["mini_shzl"] = "小程序-神话再临",
  ["mini_ex"] = "小程序界",
}

General:new(extension, "mini__caocao", "wei", 4):addSkills { "mini__jianxiong", "hujia" }
Fk:loadTranslationTable{
  ["mini__caocao"] = "曹操",
  ["#mini__caocao"] = "魏武帝",
}

General:new(extension, "mini__xuchu", "wei", 4):addSkills { "mini__luoyi" }
Fk:loadTranslationTable{
  ["mini__xuchu"] = "许褚",
  ["#mini__xuchu"] = "虎痴",
  ["illustrator:mini__xuchu"] = "巴萨小马",
}

General:new(extension, "mini__guanyu", "shu", 4):addSkills { "wusheng", "mini__qinglong" }
Fk:loadTranslationTable{
  ["mini__guanyu"] = "关羽",
  ["#mini__guanyu"] = "美髯公",
  ["illustrator:mini__guanyu"] = "凡果",
}

General:new(extension, "mini__zhangfei", "shu", 4):addSkills { "paoxiao", "mini__shemao" }
Fk:loadTranslationTable{
  ["mini__zhangfei"] = "张飞",
  ["#mini__zhangfei"] = "万夫不当",
  ["illustrator:mini__zhangfei"] = "凡果",
}

General:new(extension, "mini__zhaoyun", "shu", 4):addSkills { "longdan", "mini__qinggang" }
Fk:loadTranslationTable{
  ["mini__zhaoyun"] = "赵云",
  ["#mini__zhaoyun"] = "少年将军",
  ["illustrator:mini__zhaoyun"] = "凡果",
}

General:new(extension, "mini__machao", "shu", 4):addSkills { "mini__tieqi", "mashu" }
Fk:loadTranslationTable{
  ["mini__machao"] = "马超",
  ["#mini__machao"] = "一骑当千",
  ["illustrator:mini__machao"] = "凡果",
}

General:new(extension, "mini__lvmeng", "wu", 4):addSkill("mini__keji")
Fk:loadTranslationTable{
  ["mini__lvmeng"] = "吕蒙",
  ["#mini__lvmeng"] = "白衣渡江",
  ["illustrator:mini__lvmeng"] = "KayaK",
}

General:new(extension, "mini__sunshangxiang", "wu", 3, 3, General.Female):addSkills { "mini__jieyin", "xiaoji" }
Fk:loadTranslationTable{
  ["mini__sunshangxiang"] = "孙尚香",
  ["#mini__sunshangxiang"] = "弓腰姬",
  ["illustrator:mini__sunshangxiang"] = "KayaK",
}

General:new(extension, "mini__yuanshu", "qun", 4):addSkills { "mini__wangzun", "mini__tongji" }
Fk:loadTranslationTable{
  ["mini__yuanshu"] = "袁术",
  ["#mini__yuanshu"] = "野心渐增",

  ["~mini__yuanshu"] = "朕乃天子，当传万世……",
}

General:new(extension, "mini__huaxiong", "qun", 6):addSkills { "mini__yaowu" }
Fk:loadTranslationTable{
  ["mini__huaxiong"] = "华雄",
  ["#mini__huaxiong"] = "飞扬跋扈",
  ["illustrator:mini__huaxiong"] = "梦回唐朝",

  ["~mini__huaxiong"] = "你！你是何人？",
}

General:new(extension, "mini__lidian", "wei", 3):addSkills { "mini__xunxun", "wangxi" }
Fk:loadTranslationTable{
  ["mini__lidian"] = "李典",
  ["#mini__lidian"] = "深明大义",
  ["illustrator:mini__lidian"] = "波子",

  ["$wangxi_mini__lidian1"] = "小隙沉舟，同心方可戮力。",
  ["$wangxi_mini__lidian2"] = "为天下苍生，自当化解私怨。",
  ["~mini__lidian"] = "恩遇极此，惶恐之至……",
}

General:new(extension, "mini_sp__xushu", "shu", 4):addSkills { "mini__zhuhai", "mini__jianyan" }
Fk:loadTranslationTable{
  ["mini_sp__xushu"] = "徐庶",
  ["#mini_sp__xushu"] = "化剑为犁",
  ["illustrator:mini_sp__xushu"] = "Zero",

  ["~mini_sp__xushu"] = "母亲……孩儿……尽孝来了……",
}

General:new(extension, "mini__xiahouyuan", "wei", 4):addSkill("mini__shensu")
Fk:loadTranslationTable{
  ["mini__xiahouyuan"] = "夏侯渊",
  ["#mini__xiahouyuan"] = "疾行的猎豹",
}

General:new(extension, "mini__caoren", "wei", 4):addSkill("mini__jushou")
Fk:loadTranslationTable{
  ["mini__caoren"] = "曹仁",
  ["#mini__caoren"] = "大将军",
}

General:new(extension, "mini__huangzhong", "shu", 4):addSkill("mini__liegong")
Fk:loadTranslationTable{
  ["mini__huangzhong"] = "黄忠",
  ["#mini__huangzhong"] = "老当益壮",
}

General:new(extension, "mini__pangtong", "shu", 3):addSkills { "mini__lianhuan", "mini__niepan" }
Fk:loadTranslationTable{
  ["mini__pangtong"] = "庞统",
  ["#mini__pangtong"] = "凤雏",
}

General:new(extension, "mini__menghuo", "shu", 4):addSkills { "mini__huoshou", "mini__zaiqi" }
Fk:loadTranslationTable{
  ["mini__menghuo"] = "孟获",
  ["#mini__menghuo"] = "南蛮王",
}

General:new(extension, "mini__jiaxu", "qun", 3):addSkills { "mini__wansha", "mini__luanwu", "weimu" }
Fk:loadTranslationTable{
  ["mini__jiaxu"] = "贾诩",
  ["#mini__jiaxu"] = "冷酷的毒士",
}

General:new(extension, "mini__zhangzhaozhanghong", "wu", 3):addSkills { "mini__zhijian", "guzheng" }
Fk:loadTranslationTable{
  ["mini__zhangzhaozhanghong"] = "张昭张纮",
  ["#mini__zhangzhaozhanghong"] = "经天纬地",
  ["illustrator:mini__zhangzhaozhanghong"] = "zoo",

  ["$guzheng_mini__zhangzhaozhanghong1"] = "臣，受先主之托，誓保江东基业！",
  ["$guzheng_mini__zhangzhaozhanghong2"] = "轻徭薄赋，以固民心！",
  ["~mini__zhangzhaozhanghong"] = "秋浓迟暮，年事已衰……",
}

General:new(extension, "mini__caiwenji", "qun", 3, 3, General.Female):addSkills { "mini__beige", "mini__duanchang" }
Fk:loadTranslationTable{
  ["mini__caiwenji"] = "蔡文姬",
  ["#mini__caiwenji"] = "异乡的孤女",

  ["~mini__caiwenji"] = "四时万物兮有盛衰，唯我愁苦兮不暂移。",
}

General:new(extension, "mini__kuailiangkuaiyue", "wei", 3):addSkills { "jianxiang", "mini__shenshi" }
Fk:loadTranslationTable{
  ["mini__kuailiangkuaiyue"] = "蒯良蒯越",
  ["#mini__kuailiangkuaiyue"] = "雍论臼谋",
  ["illustrator:mini__kuailiangkuaiyue"] = "陈层",

  ["$jianxiang_mini__kuailiangkuaiyue1"] = "以曹公之名，定能拔擢我等。",
  ["$jianxiang_mini__kuailiangkuaiyue2"] = "凭吾二人，则可稳坐荆州。",
  ["~mini__kuailiangkuaiyue"] = "荆襄安稳日久，人心思变呐。",
}

General:new(extension, "mini__yanyan", "shu", 4):addSkills { "mini__juzhan" }
Fk:loadTranslationTable{
  ["mini__yanyan"] = "严颜",
  ["#mini__yanyan"] = "断头将军",
  ["illustrator:mini__yanyan"] = "君桓文化",
}

General:new(extension, "mini__wangping", "shu", 4):addSkills { "feijun", "mini__binglue" }
Fk:loadTranslationTable{
  ["mini__wangping"] = "王平",
  ["#mini__wangping"] = "兵谋以致用",
  ["illustrator:mini__wangping"] = "枭瞳",

  ["$feijun_mini__wangping1"] = "我军不动则已，动则无人可敌！",
  ["$feijun_mini__wangping2"] = "其精兵已成劲旅，此战须为先锋！",
  ["~mini__wangping"] = "这书信，我能识的只有一二……",
}

General:new(extension, "mini__sunliang", "wu", 3):addSkills { "mini__kuizhu", "mini__chezheng", "lijun" }
Fk:loadTranslationTable{
  ["mini__sunliang"] = "孙亮",
  ["#mini__sunliang"] = "寒江枯木",
  ["illustrator:mini__sunliang"] = "梦回唐朝",

  ["$lijun_mini__sunliang1"] = "能征善战，乃我东吴长久之风。",
  ["$lijun_mini__sunliang2"] = "重赏之下，必有勇夫。",
  ["~mini__sunliang"] = "君不君，臣不臣，此国之悲……",
}

General:new(extension, "mini__lukang", "wu", 4):addSkills { "qianjie", "mini__jueyan", "huairou" }
Fk:loadTranslationTable{
  ["mini__lukang"] = "陆抗",
  ["#mini__lukang"] = "社稷之瑰宝",
  ["illustrator:mini__lukang"] = "成都劲心",

  ["$qianjie_mini__lukang1"] = "壁立千仞，无欲则刚。",
  ["$qianjie_mini__lukang2"] = "少聆父训，更应秉谦守节。",
  ["$huairou_mini__lukang1"] = "铸剑以为农器，放牛马于原薮。",
  ["$huairou_mini__lukang2"] = "家无离旷之思，民无战斗之患。",
  ["$lianying_mini__lukang1"] = "乘势而进，破晋夺胜！",
  ["$lianying_mini__lukang2"] = "卫我大吴之战，就在今日得胜！",
  ["~mini__lukang"] = "陛下不听臣言，实留后患啊……",
}

General:new(extension, "mini__godguanyu", "god", 5):addSkills { "mini__wushen" }
Fk:loadTranslationTable{
  ["mini__godguanyu"] = "神关羽",
  ["#mini__godguanyu"] = "神鬼再临",
  ["illustrator:mini__godguanyu"] = "枭瞳",

  ["~mini__godguanyu"] = "夙愿已了，魂归地府。",
}

General:new(extension, "mini__godlvmeng", "god", 3):addSkills { "shelie", "mini__gongxin" }
Fk:loadTranslationTable{
  ["mini__godlvmeng"] = "神吕蒙",
  ["#mini__godlvmeng"] = "圣光之国士",

  ["$shelie_mini__godlvmeng1"] = "森罗万法，吾皆有所长。",
  ["$shelie_mini__godlvmeng2"] = "以古为鉴，天地轮回皆可参。",
  ["~mini__godlvmeng"] = "世间因果，皆因恩怨二字……",
}

General:new(extension, "mini__godzhugeliang", "god", 3):addSkills { "mini__qixing", "mini__tianfa", "mini_jifeng" }
Fk:loadTranslationTable{
  ["mini__godzhugeliang"] = "神诸葛亮",
  ["#mini__godzhugeliang"] = "赤壁的妖术师",
}

General:new(extension, "mini__godcaocao", "god", 3):addSkills { "mini__guixin", "feiying" }
Fk:loadTranslationTable{
  ["mini__godcaocao"] = "神曹操",
  ["#mini__godcaocao"] = "超世之英杰",
  ["illustrator:mini__godcaocao"] = "alien",

  ["~mini__godcaocao"] = "盈缩之期，不但在天……",
}

General:new(extension, "mini__godliubei", "god", 6):addSkills { "mini__longnu", "mini__jieying" }
Fk:loadTranslationTable{
  ["mini__godliubei"] = "神刘备",
  ["#mini__godliubei"] = "誓守桃园义",
  ["illustrator:mini__godliubei"] = "XXX",

  ["~mini__godliubei"] = "鹡鸰在原，来生再聚。",
}

General:new(extension, "mini_ex__zhenji", "wei", 3, 3, General.Female):addSkills { "mini_ex__luoshen", "qingguo" }
Fk:loadTranslationTable{
  ["mini_ex__zhenji"] = "界甄姬",
  ["#mini_ex__zhenji"] = "薄幸的美人",
  ["illustrator:mini_ex__zhenji"] = "君桓文化",

  ["$qingguo_mini_ex__zhenji1"] = "一顾倾人城，再顾倾人国。",
  ["$qingguo_mini_ex__zhenji2"] = "北方有佳人，绝世而独立。",
  ["~mini_ex__zhenji"] = "行行重行行，与君生别离。",
}

General:new(extension, "mini_ex__zhaoyun", "shu", 4):addSkills { "mini_ex__longdan", "mini_ex__yajiao" }
Fk:loadTranslationTable{
  ["mini_ex__zhaoyun"] = "界赵云",
  ["#mini_ex__zhaoyun"] = "虎威将军",
  ["illustrator:mini_ex__zhaoyun"] = "枭瞳",
}

General:new(extension, "mini_ex__huangyueying", "shu", 3, 3, General.Female):addSkills { "mini_ex__jizhi", "mini_ex__qicai" }
Fk:loadTranslationTable{
  ["mini_ex__huangyueying"] = "界黄月英",
  ["#mini_ex__huangyueying"] = "归隐的杰女",

  ["~mini_ex__huangyueying"] = "先生，何时归来……",
}

General:new(extension, "mini_ex__xiahouyuan", "wei", 4):addSkills { "mini_ex__shensu" }
Fk:loadTranslationTable{
  ["mini_ex__xiahouyuan"] = "界夏侯渊",
  ["#mini_ex__xiahouyuan"] = "疾行的猎豹",
  ["illustrator:mini_ex__xiahouyuan"] = "瞌瞌一休",

  ["~mini_ex__xiahouyuan"] = "吾命休矣，遂成竖子之名……",
}

General:new(extension, "mini_ex__huangzhong", "shu", 4):addSkills { "mini_ex__liegong" }
Fk:loadTranslationTable{
  ["mini_ex__huangzhong"] = "界黄忠",
  ["#mini_ex__huangzhong"] = "老当益壮",
  ["illustrator:mini_ex__huangzhong"] = "第七个桔子", -- 没金饮羽

  ["~mini_ex__huangzhong"] = "真哉，老将无用矣。",
}

General:new(extension, "mini_ex__weiyan", "shu", 4):addSkills { "mini__kuanggu", "m_ex__qimou"}
Fk:loadTranslationTable{
  ["mini_ex__weiyan"] = "界魏延",
  ["#mini_ex__weiyan"] = "嗜血的独狼",
  ["illustrator:mini_ex__weiyan"] = "凝聚永恒",

  ["~mini_ex__weiyan"] = "吾戎马一生，竟死于小人之手！",
}

General:new(extension, "mini_ex__wolong", "shu", 3):addSkills { "mini_ex__huoji", "mini_ex__kanpo" }
Fk:loadTranslationTable{
  ["mini_ex__wolong"] = "界卧龙诸葛亮",
  ["#mini_ex__wolong"] = "卧龙",
}

General:new(extension, "mini_ex__yuanshao", "qun", 4):addSkills { "mini_ex__luanji" }
Fk:loadTranslationTable{
  ["mini_ex__yuanshao"] = "界袁绍",
  ["#mini_ex__yuanshao"] = "高贵的名门",
  ["illustrator:mini_ex__yuanshao"] = "兴游",

  ["~mini_ex__yuanshao"] = "袁门不幸啊……",
}

General:new(extension, "mini_ex__pangde", "qun", 4):addSkills { "mashu", "mini_ex__mengjin" }
Fk:loadTranslationTable{
  ["mini_ex__pangde"] = "界庞德",
  ["#mini_ex__pangde"] = "周苛之节",

  ["~mini_ex__pangde"] = "堂堂八尺男儿，安肯屈身属贼？",
}

General:new(extension, "mini_ex__zuoci", "qun", 3):addSkills { "ol_ex__huashen", "mini_ex__xinsheng" }
Fk:loadTranslationTable{
  ["mini_ex__zuoci"] = "界左慈",
  ["#mini_ex__zuoci"] = "迷之仙人",
  ["illustrator:mini_ex__zuoci"] = "alien",

  ["$ol_ex__huashen_mini_ex__zuoci1"] = "世间万物，贫道皆可化为其形。",
  ["$ol_ex__huashen_mini_ex__zuoci2"] = "尘身土塑，唯魂魄难得。",
  ["~mini_ex__zuoci"] = "仙人之逝，魂归九天。",
}

return extension
