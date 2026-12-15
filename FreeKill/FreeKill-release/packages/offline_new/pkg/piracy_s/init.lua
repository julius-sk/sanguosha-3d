local extension = Package:new("piracy_s")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/piracy_s/skills")

Fk:loadTranslationTable{
  ["piracy_s"] = "线下-官盗S系列",
  ["ofl_evil"] = "线下",
}

local generals = {}  --绕过变量上限的东西

generals.ofl__zhaoyun = General:new(extension, "ofl__zhaoyun", "shu", 4)
generals.ofl__zhaoyun:addSkills { "ofl__qijin", "ofl__qichu", "ofl__longxin" }
generals.ofl__zhaoyun.headnote = "S2063赵子龙传"
Fk:loadTranslationTable{
  ["ofl__zhaoyun"] = "赵云",
  ["#ofl__zhaoyun"] = "寒光凛然",
  ["illustrator:ofl__zhaoyun"] = "木碗Rae",
}

generals.ofl__guanyu = General:new(extension, "ofl__guanyu", "shu", 4)
generals.ofl__guanyu:addSkills { "wusheng", "ofl__zhonghun", "nuzhan" }
generals.ofl__guanyu.headnote = "S2065关云长传"
Fk:loadTranslationTable{
  ["ofl__guanyu"] = "关羽",
  ["#ofl__guanyu"] = "神武绝伦",
  ["illustrator:ofl__guanyu"] = "木美人",
}

generals.ofl__wolong = General:new(extension, "ofl__wolong", "shu", 3)
generals.ofl__wolong:addSkills { "ofl__zhijiz", "ofl__jiefeng", "kongcheng" }
generals.ofl__wolong.headnote = "S2066武将传之卧龙诸葛亮"
Fk:loadTranslationTable{
  ["ofl__wolong"] = "卧龙诸葛亮",
  ["#ofl__wolong"] = "谋定天下",
  ["illustrator:ofl__wolong"] = "第七个桔子",
}

generals.ofl2__zhaoyun = General:new(extension, "ofl2__zhaoyun", "shu", 4)
generals.ofl2__zhaoyun:addSkills { "longdan", "ofl__huiqiang", "ofl__huntu" }
generals.ofl2__zhaoyun.headnote = "S2067武将传之武神赵子龙"
Fk:loadTranslationTable{
  ["ofl2__zhaoyun"] = "赵云",
  ["#ofl2__zhaoyun"] = "单骑救主",
  ["illustrator:ofl2__zhaoyun"] = "天空之城",
}

generals.ofl3__simayi = General:new(extension, "ofl3__simayi", "wei", 3)
generals.ofl3__simayi:addSkills { "ex__fankui", "ex__guicai", "ofl__zhonghu" }
generals.ofl3__simayi.headnote = "S2068武将传之大军师司马懿"
Fk:loadTranslationTable{
  ["ofl3__simayi"] = "司马懿",
  ["#ofl3__simayi"] = "大军师",
  ["illustrator:ofl3__simayi"] = "DH",
}

generals.ofl__machao = General:new(extension, "ofl__machao", "shu", 4)
generals.ofl__machao:addSkills { "mashu", "tieqi", "ofl__weihou" }
generals.ofl__machao.headnote = "S2069武将传之西凉雄狮马超"
Fk:loadTranslationTable{
  ["ofl__machao"] = "马超",
  ["#ofl__machao"] = "西凉雄狮",
  ["illustrator:ofl__machao"] = "depp",
}

generals.ofl2__guojia = General:new(extension, "ofl2__guojia", "wei", 3)
generals.ofl2__guojia:addSkills { "yiji", "ofl__quanmou" }
generals.ofl2__guojia.headnote = "S2070武将传之旷世奇才郭嘉"
Fk:loadTranslationTable{
  ["ofl2__guojia"] = "郭嘉",
  ["#ofl2__guojia"] = "旷世奇才",
  ["illustrator:ofl2__guojia"] = "木美人",
}

generals.ofl4__simayi = General:new(extension, "ofl4__simayi", "wei", 3)
generals.ofl4__simayi:addSkills { "ex__guicai", "ofl__huxiao" }
generals.ofl4__simayi.headnote = "S2073虎啸龙吟"
Fk:loadTranslationTable{
  ["ofl4__simayi"] = "司马懿",
  ["#ofl4__simayi"] = "冢虎",
  ["illustrator:ofl4__simayi"] = "木美人",
}

generals.ofl2__wolong = General:new(extension, "ofl2__wolong", "shu", 3)
generals.ofl2__wolong:addSkills { "ofl__guanxing", "ofl__longyin" }
generals.ofl2__wolong.headnote = "S2073虎啸龙吟"
Fk:loadTranslationTable{
  ["ofl2__wolong"] = "卧龙诸葛亮",
  ["#ofl2__wolong"] = "卧龙",
  ["illustrator:ofl2__wolong"] = "biou09",
}

generals.ofl__caopi = General:new(extension, "ofl__caopi", "wei", 3)
generals.ofl__caopi:addSkills { "ofl__jianwei", "fangzhu", "songwei" }
generals.ofl__caopi.headnote = "S2075武将传之霸业天子曹丕"
Fk:loadTranslationTable{
  ["ofl__caopi"] = "曹丕",
  ["#ofl__caopi"] = "霸业天子",
  ["illustrator:ofl__caopi"] = "biou09",
}

generals.ofl3__lvbu = General:new(extension, "ofl3__lvbu", "qun", 5)
generals.ofl3__lvbu:addSkills { "ofl__wushuang", "ofl__xiuluo" }
generals.ofl3__lvbu.headnote = "S2076武将传之血修罗吕布"
Fk:loadTranslationTable{
  ["ofl3__lvbu"] = "吕布",
  ["#ofl3__lvbu"] = "血修罗",
  ["illustrator:ofl3__lvbu"] = "干橘子",
}

generals.ofl2__jiaxu = General:new(extension, "ofl2__jiaxu", "qun", 3)
generals.ofl2__jiaxu:addSkills { "ofl__yice", "luanwu" }
generals.ofl2__jiaxu.headnote = "S2079武将传之乱武天下贾诩"
Fk:loadTranslationTable{
  ["ofl2__jiaxu"] = "贾诩",
  ["#ofl2__jiaxu"] = "乱武天下",
  ["illustrator:ofl2__jiaxu"] = "木美人",
}

generals.ofl4__zhouyu = General:new(extension, "ofl4__zhouyu", "wu", 3)
generals.ofl4__zhouyu:addSkills { "ofl4__shiyin", "ofl__quwu", "ofl__liaozou" }
generals.ofl4__zhouyu.headnote = "S2080武将传之英才盖世周瑜"
Fk:loadTranslationTable{
  ["ofl4__zhouyu"] = "周瑜",
  ["#ofl4__zhouyu"] = "英才盖世",
  ["illustrator:ofl4__zhouyu"] = "种风彦",
}

generals.ofl__caozhi = General:new(extension, "ofl__caozhi", "wei", 3)
generals.ofl__caozhi:addSkills { "liushang", "qibu" }
generals.ofl__caozhi.headnote = "S2081武将传之陈思王曹植"
Fk:loadTranslationTable{
  ["ofl__caozhi"] = "曹植",
  ["#ofl__caozhi"] = "陈思王",
  ["illustrator:ofl__caozhi"] = "兴游",
}

generals.ofl__nianshou = General:new(extension, "ofl__nianshou", "qun", 4)
generals.ofl__nianshou:addSkills { "xiangrui" }
generals.ofl__nianshou.headnote = "S3018三国杀之新春版"
Fk:loadTranslationTable{
  ["ofl__nianshou"] = "年兽",
  ["#ofl__nianshou"] = "天之异象",
  ["illustrator:ofl__nianshou"] = "三国杀online",
}

generals.ofl2__godmachao = General:new(extension, "ofl2__godmachao", "god", 4)
generals.ofl2__godmachao:addSkills { "ofl2__shouli", "ofl2__hengwu" }
generals.ofl2__godmachao.headnote = "S0-004神威九伐"
Fk:loadTranslationTable{
  ["ofl2__godmachao"] = "神马超",
  ["#ofl2__godmachao"] = "神威天将军",
  ["illustrator:ofl2__godmachao"] = "biou09",

  ["~ofl2__godmachao"] = "七情难掩，六欲难消，何谓之神？",
}

generals.ofl__godjiangwei = General:new(extension, "ofl__godjiangwei", "god", 4)
generals.ofl__godjiangwei:addSkills { "tianren", "ofl__jiufa", "ofl__pingxiang" }
generals.ofl__godjiangwei.headnote = "S0-004神威九伐"
Fk:loadTranslationTable{
  ["ofl__godjiangwei"] = "神姜维",
  ["#ofl__godjiangwei"] = "怒麟布武",
  ["illustrator:ofl__godjiangwei"] = "错落宇宙",

  ["$tianren_ofl__godjiangwei1"] = "残兵盘据雄关险，独梁力支大厦倾！",
  ["$tianren_ofl__godjiangwei2"] = "雄关高岭壮英姿，一腔热血谱汉风。",
  ["~ofl__godjiangwei"] = "残阳晦月映秋霜，天命不再计成空。",
}

generals.ofl__godxunyu = General:new(extension, "ofl__godxunyu", "god", 3)
generals.ofl__godxunyu:addSkills { "ofl__tianzuo", "ofl__lingce", "ofl__dinghan" }
generals.ofl__godxunyu.headnote = "S0-005灵策定汉"
Fk:loadTranslationTable{
  ["ofl__godxunyu"] = "神荀彧",
  ["#ofl__godxunyu"] = "洞心先识",
  ["illustrator:ofl__godxunyu"] = "自挂东南枝",
}

generals.ofl2__godlvmeng = General:new(extension, "ofl2__godlvmeng", "god", 3)
generals.ofl2__godlvmeng:addSkills { "ofl2__shelie", "ofl2__gongxin" }
generals.ofl2__godlvmeng.headnote = "S0-006圣光国士"
Fk:loadTranslationTable{
  ["ofl2__godlvmeng"] = "神吕蒙",
  ["#ofl2__godlvmeng"] = "圣光之国士",
  ["illustrator:ofl2__godlvmeng"] = "DH",
}

generals.ofl__mateng = General:new(extension, "ofl__mateng", "qun", 4)
generals.ofl__mateng:addSkills { "mashu", "ofl__fubo" }
generals.ofl__mateng.headnote = "S1016虎牢关之战"
Fk:loadTranslationTable{
  ["ofl__mateng"] = "马腾",
  ["#ofl__mateng"] = "驰骋西陲",
  ["illustrator:ofl__mateng"] = "DH",
}

generals.ofl__kongrong = General:new(extension, "ofl__kongrong", "qun", 4)
generals.ofl__kongrong:addSkills { "ofl__mingshi", "ty__lirang" }
generals.ofl__kongrong.headnote = "S1016虎牢关之战"
Fk:loadTranslationTable{
  ["ofl__kongrong"] = "孔融",
  ["#ofl__kongrong"] = "凛然重义",
  ["illustrator:ofl__kongrong"] = "苍月白龙",
}

--S1017赤壁之战
--S1018界桥之战
--S1031真武试炼-赵云传
--S1034战役篇-天下一统

generals.ofl__zhugeliang = General:new(extension, "ofl__zhugeliang", "shu", 3)
generals.ofl__zhugeliang:addSkills { "kongcheng", "ofl__qixingz" }
generals.ofl__zhugeliang.headnote = "S1058三国杀空城计 诸葛亮"
Fk:loadTranslationTable{
  ["ofl__zhugeliang"] = "诸葛亮",
  ["#ofl__zhugeliang"] = "空城退敌",
  ["illustrator:ofl__zhugeliang"] = "聚一工作室",
}

generals.ofl__guojia = General:new(extension, "ofl__guojia", "wei", 3)
generals.ofl__guojia:addSkills { "tiandu", "ofl__qizuo" }
generals.ofl__guojia.headnote = "S1059乱世奇佐 郭嘉"
Fk:loadTranslationTable{
  ["ofl__guojia"] = "郭嘉",
  ["#ofl__guojia"] = "乱世奇佐",
  ["illustrator:ofl__guojia"] = "小牛",
}

generals.ofl__lvbu = General:new(extension, "ofl__lvbu", "qun", 4)
generals.ofl__lvbu:addSkills { "wushuang", "ofl__sheji" }
generals.ofl__lvbu.headnote = "S1061竞技标准版"
Fk:loadTranslationTable{
  ["ofl__lvbu"] = "吕布",
  ["#ofl__lvbu"] = "武的化身",
  ["illustrator:ofl__lvbu"] = "7点Game",
}

generals.ofl__dongzhuo = General:new(extension, "ofl__dongzhuo", "qun", 4)
generals.ofl__dongzhuo:addSkills { "ofl__hengzheng" }
generals.ofl__dongzhuo.headnote = "S1061竞技标准版"
Fk:loadTranslationTable{
  ["ofl__dongzhuo"] = "董卓",
  ["#ofl__dongzhuo"] = "魔王",
  ["illustrator:ofl__dongzhuo"] = "巴萨小马",
}

generals.ofl2__zhouyu = General:new(extension, "ofl2__zhouyu", "wu", 3)
generals.ofl2__zhouyu:addSkills { "yingzi", "ofl__shiyin" }
generals.ofl2__zhouyu.headnote = "S1062少年英姿 周瑜"
Fk:loadTranslationTable{
  ["ofl2__zhouyu"] = "周瑜",
  ["#ofl2__zhouyu"] = "少年英姿",
  ["illustrator:ofl2__zhouyu"] = "木美人",
}

generals.ofl__jiaxu = General:new(extension, "ofl__jiaxu", "qun", 3)
generals.ofl__jiaxu:addSkills { "wansha", "ofl__qupo", "ofl__baoquan" }
generals.ofl__jiaxu.headnote = "S1066控魂驱魄 贾诩"
Fk:loadTranslationTable{
  ["ofl__jiaxu"] = "贾诩",
  ["#ofl__jiaxu"] = "控魂驱魄",
  ["illustrator:ofl__jiaxu"] = "光域",
}

generals.ofl2__simayi = General:new(extension, "ofl2__simayi", "jin", 3)
generals.ofl2__simayi:addSkills { "yingshis", "ofl__quanyi" }
generals.ofl2__simayi.headnote = "S1067鹰视狼顾 司马懿"
Fk:loadTranslationTable{
  ["ofl2__simayi"] = "司马懿",
  ["#ofl2__simayi"] = "鹰视狼顾",
  ["illustrator:ofl2__simayi"] = "绘聚艺堂",
}

generals.ofl3__guanyu = General:new(extension, "ofl3__guanyu", "wei", 4)
generals.ofl3__guanyu.subkingdom = "shu"
generals.ofl3__guanyu:addSkills { "ex__wusheng", "ofl__nuchen", "ofl__yijue" }
generals.ofl3__guanyu.headnote = "S1074过关斩将"
Fk:loadTranslationTable{
  ["ofl3__guanyu"] = "关羽",
  ["#ofl3__guanyu"] = "汉寿亭侯",
  ["illustrator:ofl3__guanyu"] = "北辰菌",
}

generals.peachchan = General:new(extension, "peachchan", "qun", 4, 4, General.Female)
generals.peachchan:addSkills { "ofl__taoyan", "ofl__yanli" }
generals.peachchan.headnote = "SX015天书乱斗"
Fk:loadTranslationTable{
  ["peachchan"] = "小桃",
  ["#peachchan"] = "虚拟偶像",
  ["illustrator:peachchan"] = "匠人绘",
}

generals.jinkchan = General:new(extension, "jinkchan", "qun", 4, 4, General.Female)
generals.jinkchan:addSkills { "ofl__shanwu", "ofl__xianli" }
generals.jinkchan.headnote = "SX015天书乱斗"
Fk:loadTranslationTable{
  ["jinkchan"] = "小闪",
  ["#jinkchan"] = "虚拟偶像",
  ["illustrator:jinkchan"] = "匠人绘",
}

generals.slashchan = General:new(extension, "slashchan", "qun", 4, 4, General.Female)
generals.slashchan:addSkills { "ofl__guisha", "ofl__shuli" }
generals.slashchan.headnote = "SX015天书乱斗"
Fk:loadTranslationTable{
  ["slashchan"] = "小杀",
  ["#slashchan"] = "虚拟偶像",
  ["illustrator:slashchan"] = "匠人绘",
}

generals.analepticchan = General:new(extension, "analepticchan", "qun", 4, 4, General.Female)
generals.analepticchan:addSkills { "ofl__meiniang", "ofl__yaoli" }
generals.analepticchan.headnote = "SX015天书乱斗"
Fk:loadTranslationTable{
  ["analepticchan"] = "小酒",
  ["#analepticchan"] = "虚拟偶像",
  ["illustrator:analepticchan"] = "匠人绘",
}

generals.indulgencechan = General:new(extension, "indulgencechan", "qun", 4, 4, General.Female)
generals.indulgencechan:addSkills { "ofl__leyu", "ofl__yuanli" }
generals.indulgencechan.headnote = "SX015天书乱斗"
Fk:loadTranslationTable{
  ["indulgencechan"] = "小乐",
  ["#indulgencechan"] = "虚拟偶像",
  ["illustrator:indulgencechan"] = "匠人绘",
}

--白起 旱魃 少昊 夸父 玄女 青龙 白虎 朱雀 玄武 共工 祝融

--S4028用间篇
--贾诩 甄姬 诸葛诞 官渡许攸 用间甘宁
generals.es__zhenji = General:new(extension, "es__zhenji", "wei", 3, 3, General.Female)
generals.es__zhenji:addSkills { "es__luoshen", "qingguo" }
generals.es__zhenji.headnote = "S4028用间篇"
Fk:loadTranslationTable{
  ["es__zhenji"] = "甄姬",
  ["#es__zhenji"] = "薄幸的美人",
  ["illustrator:es__zhenji"] = "石婵",
}

generals.ofl__caorui = General:new(extension, "ofl__caorui", "wei", 3)
generals.ofl__caorui:addSkills { "ofl__huituo", "ofl__mingjian", "xingshuai" }
generals.ofl__caorui.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__caorui"] = "曹叡",
  ["#ofl__caorui"] = "魏明帝",
  ["illustrator:ofl__caorui"] = "第七个桔子",

  ["$xingshuai_ofl__caorui1"] = "兴衰皆由人定，岂能独赖天命。",
  ["$xingshuai_ofl__caorui2"] = "吾国之兴衰还望诸位一力护持。",
  ["~ofl__caorui"] = "将相协力……魏室……可兴……",
}

generals.ofl__simayi = General:new(extension, "ofl__simayi", "wei", 4)
generals.ofl__simayi:addSkills { "ofl__yanggu", "ofl__zuifu" }
generals.ofl__simayi.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__simayi"] = "司马懿",
  ["#ofl__simayi"] = "总齐八荒",
  ["illustrator:ofl__simayi"] = "木美人",
}

generals.ofl__gongsunyuan = General:new(extension, "ofl__gongsunyuan", "qun", 4)
generals.ofl__gongsunyuan:addSkills { "ofl__xuanshi", "ofl__xiongye" }
generals.ofl__gongsunyuan.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__gongsunyuan"] = "公孙渊",
  ["#ofl__gongsunyuan"] = "无节燕主",
  ["illustrator:ofl__gongsunyuan"] = "第七个桔子",
}

generals.ofl__gongsunzan = General:new(extension, "ofl__gongsunzan", "qun", 4)
generals.ofl__gongsunzan:addSkills { "ofl__qizhen", "yicong", "ofl__mujun" }
generals.ofl__gongsunzan.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__gongsunzan"] = "公孙瓒",
  ["#ofl__gongsunzan"] = "白马将军",
  ["illustrator:ofl__gongsunzan"] = "沉睡千年",
}

generals.ofl__yuanshao = General:new(extension, "ofl__yuanshao", "qun", 4)
generals.ofl__yuanshao:addSkills { "ofl__sudi", "ofl__qishe", "ofl__linzhen" }
generals.ofl__yuanshao.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__yuanshao"] = "袁绍",
  ["#ofl__yuanshao"] = "一往无前",
  ["illustrator:ofl__yuanshao"] = "铁杵文化",
}

generals.ofl__wenchou = General:new(extension, "ofl__wenchou", "qun", 4)
generals.ofl__wenchou:addSkills { "ofl__xuezhan", "ofl__lizhen" }
generals.ofl__wenchou.headnote = "S7001幽燕烽火"
Fk:loadTranslationTable{
  ["ofl__wenchou"] = "文丑",
  ["#ofl__wenchou"] = "一夫之勇",
  ["illustrator:ofl__wenchou"] = "错落宇宙",
}

generals.ofl__zhangzhao = General:new(extension, "ofl__zhangzhao", "wu", 3)
generals.ofl__zhangzhao:addSkills { "ofl__boyan", "ofl__jianshi" }
generals.ofl__zhangzhao.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__zhangzhao"] = "张昭",
  ["#ofl__zhangzhao"] = "直言劝谏",
  ["illustrator:ofl__zhangzhao"] = "鬼画府",
}

generals.ofl__lusu = General:new(extension, "ofl__lusu", "wu", 3)
generals.ofl__lusu:addSkills { "ofl__dimeng", "ofl__zhoujil" }
generals.ofl__lusu.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__lusu"] = "鲁肃",
  ["#ofl__lusu"] = "独断的外交家",
  ["illustrator:ofl__lusu"] = "NOVART",
}

generals.ofl2__zhugeliang = General:new(extension, "ofl2__zhugeliang", "shu", 3, 4)
generals.ofl2__zhugeliang:addSkills { "ofl__qibian", "ofl__cailve" }
generals.ofl2__zhugeliang.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl2__zhugeliang"] = "诸葛亮",
  ["#ofl2__zhugeliang"] = "舌战群儒",
  ["illustrator:ofl2__zhugeliang"] = "枭瞳",
}

generals.ofl__huanggai = General:new(extension, "ofl__huanggai", "wu", 4, 5)
generals.ofl__huanggai:addSkills { "ofl__liezhou", "ofl__zhaxiang" }
generals.ofl__huanggai.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__huanggai"] = "黄盖",
  ["#ofl__huanggai"] = "火神的先驱",
  ["illustrator:ofl__huanggai"] = "铁杵文化",
}

generals.ofl3__zhouyu = General:new(extension, "ofl3__zhouyu", "wu", 3)
generals.ofl3__zhouyu:addSkills { "ofl__sashuang", "ofl__huoce" }
generals.ofl3__zhouyu.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl3__zhouyu"] = "周瑜",
  ["#ofl3__zhouyu"] = "红莲耀世",
  ["illustrator:ofl3__zhouyu"] = "橙子z君",
}

generals.ofl__caocao = General:new(extension, "ofl__caocao", "wei", 4)
generals.ofl__caocao:addSkills { "ofl__lijunc", "ofl__tongbei" }
generals.ofl__caocao.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__caocao"] = "曹操",
  ["#ofl__caocao"] = "鲸吞江东",
  ["illustrator:ofl__caocao"] = "三叠纪",
}

generals.ofl__caoren = General:new(extension, "ofl__caoren", "wei", 4)
generals.ofl__caoren:addSkills { "ofl__beirong", "ofl__yujun" }
generals.ofl__caoren.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__caoren"] = "曹仁",
  ["#ofl__caoren"] = "镇守南郡",
  ["illustrator:ofl__caoren"] = "biou09",
}

generals.ofl__pangtong = General:new(extension, "ofl__pangtong", "wei", 3)
generals.ofl__pangtong.subkingdom = "wu"
generals.ofl__pangtong:addSkills { "ofl__lianhuan", "ofl__suozhou", "ofl__yuhuop" }
generals.ofl__pangtong.headnote = "S7002荆扬对垒"
Fk:loadTranslationTable{
  ["ofl__pangtong"] = "庞统",
  ["#ofl__pangtong"] = "铁索连舟",
  ["illustrator:ofl__pangtong"] = "DH",
}

generals.ofl__caosong = General:new(extension, "ofl__caosong", "wei", 4)
generals.ofl__caosong:addSkills { "ofl__lilu", "ofl__yizhengc" }
generals.ofl__caosong.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__caosong"] = "曹嵩",
  ["#ofl__caosong"] = "醉梦折冲",
  ["illustrator:ofl__caosong"] = "MUMU",

  ["~ofl__caosong"] = "住手！我乃曹孟德之、啊！",
}

generals.ofl__chengyu = General:new(extension, "ofl__chengyu", "wei", 3)
generals.ofl__chengyu:addSkills { "ofl__liaofu", "ofl__jinshou" }
generals.ofl__chengyu.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__chengyu"] = "程昱",
  ["#ofl__chengyu"] = "腹藉千军",
  ["illustrator:ofl__chengyu"] = "Jarvis",
}

generals.ofl4__caocao = General:new(extension, "ofl4__caocao", "wei", 4)
generals.ofl4__caocao:addSkills { "ofl__jingju", "ofl__sitong" }
generals.ofl4__caocao.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl4__caocao"] = "曹操",
  ["#ofl4__caocao"] = "兴兵血仇",
  ["illustrator:ofl4__caocao"] = "墨心绘意",
}

generals.ofl__xunyu = General:new(extension, "ofl__xunyu", "wei", 3)
generals.ofl__xunyu:addSkills { "ofl__jianjing", "ofl__dishou" }
generals.ofl__xunyu.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__xunyu"] = "荀彧",
  ["#ofl__xunyu"] = "令君劝战",
  ["illustrator:ofl__xunyu"] = "墨心绘意",

  ["~ofl__xunyu"] = "百无一用，是书生。",
}

generals.ofl__chengong = General:new(extension, "ofl__chengong", "qun", 3)
generals.ofl__chengong:addSkills { "ty_ex__mingce", "ofl__jiaozheng" }
generals.ofl__chengong.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__chengong"] = "陈宫",
  ["#ofl__chengong"] = "刚直壮烈",
  ["illustrator:ofl__chengong"] = "墨心绘意",

  ["$ty_ex__mingce_ofl__chengong1"] = "宁侍庸主餐风露，不从奸雄享社稷！",
  ["$ty_ex__mingce_ofl__chengong2"] = "智佐吕奉先，计赚兖州城！",
  ["~ofl__chengong"] = "此生无悔，唯愧奉先。",
}

generals.ofl__zhangkai = General:new(extension, "ofl__zhangkai", "qun", 4)
generals.ofl__zhangkai:addSkills { "ofl__qingjin" }
generals.ofl__zhangkai.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__zhangkai"] = "张闿",
  ["#ofl__zhangkai"] = "财靡欲壑",
  ["illustrator:ofl__zhangkai"] = "墨心绘意",
}

generals.ofl4__lvbu = General:new(extension, "ofl4__lvbu", "qun", 5)
generals.ofl4__lvbu:addSkills { "ofl__xiaoxi", "ofl__fenqi" }
generals.ofl4__lvbu.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl4__lvbu"] = "吕布",
  ["#ofl4__lvbu"] = "虓烬飞将",
  ["illustrator:ofl4__lvbu"] = "第七个桔子",
}

generals.ofl__zhangmiao = General:new(extension, "ofl__zhangmiao", "qun", 4)
generals.ofl__zhangmiao:addSkills { "ofl__mouni", "ofl__zongfan" }
generals.ofl__zhangmiao.headnote = "S7003徐兖纵横"
Fk:loadTranslationTable{
  ["ofl__zhangmiao"] = "张邈",
  ["#ofl__zhangmiao"] = "据兖以观",
  ["illustrator:ofl__zhangmiao"] = "凝聚永恒",

  ["~ofl__zhangmiao"] = "术援兵未至，吾已先亡。",
}

generals.ofl__mayunlu = General:new(extension, "ofl__mayunlu", "shu", 4, 4, General.Female)
generals.ofl__mayunlu:addSkills { "ofl__fengpo", "ofl__shichen", "mashu" }
generals.ofl__mayunlu.headnote = "S4037关山凤鸣"
Fk:loadTranslationTable{
  ["ofl__mayunlu"] = "马云騄",
  ["#ofl__mayunlu"] = "关山凤鸣",
  ["illustrator:ofl__mayunlu"] = "云涯",

  ["~ofl__mayunlu"] = "夫君……定要尽除贼寇……",
}

generals.ofl__godlvbu = General:new(extension, "ofl__godlvbu", "god", 8)
generals.ofl__godlvbu:addSkills { "ofl__shenwei", "ofl2__xiuluo", "ofl__duomo" }
generals.ofl__godlvbu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl__godlvbu"] = "神吕布",
  ["#ofl__godlvbu"] = "魔神再临",
  ["illustrator:ofl__godlvbu"] = "云涯",
}

generals.ofl5__lvbu = General:new(extension, "ofl5__lvbu", "qun", 5)
generals.ofl5__lvbu:addSkills { "ofl__moji", "wushuang", "ofl__jiwu" }
generals.ofl5__lvbu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl5__lvbu"] = "吕布",
  ["#ofl5__lvbu"] = "太虚幻魇",
  ["illustrator:ofl5__lvbu"] = "彭宇",
}

generals.ofl4__guanyu = General:new(extension, "ofl4__guanyu", "shu", 5)
generals.ofl4__guanyu:addSkills { "ofl__wusheng", "nuzhan", "ofl__jinmo" }
generals.ofl4__guanyu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl4__guanyu"] = "关羽",
  ["#ofl4__guanyu"] = "太虚幻魇",
  ["illustrator:ofl4__guanyu"] = "凝聚永恒",
}

generals.ofl5__guanyu = General:new(extension, "ofl5__guanyu", "qun", 5)
generals.ofl5__guanyu:addSkills { "ofl__chue", "ofl__zhongyi" }
generals.ofl5__guanyu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl5__guanyu"] = "侠关羽",
  ["#ofl5__guanyu"] = "义薄云天",
  ["illustrator:ofl5__guanyu"] = "zoo",
}

generals.ofl__godlvmeng = General:new(extension, "ofl__godlvmeng", "god", 3)
generals.ofl__godlvmeng:addSkills { "ofl__shelie", "ofl__gongxin" }
generals.ofl__godlvmeng.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl__godlvmeng"] = "神吕蒙",
  ["#ofl__godlvmeng"] = "白衣渡江",
  ["illustrator:ofl__godlvmeng"] = "魔奇士",

  ["~ofl__godlvmeng"] = "终是逃不开追魂索命之咒。",
}

generals.ofl__godzhugeliang = General:new(extension, "ofl__godzhugeliang", "god", 3)
generals.ofl__godzhugeliang:addSkills { "qixing", "ofl__kuangfeng", "ofl__dawu" }
generals.ofl__godzhugeliang.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl__godzhugeliang"] = "神诸葛亮",
  ["#ofl__godzhugeliang"] = "观星唤雨",
  ["illustrator:ofl__godzhugeliang"] = "魔奇士",

  ["~ofl__godzhugeliang"] = "天命，终究是在他的那边……",
}

generals.ofl3__godzhouyu = General:new(extension, "ofl3__godzhouyu", "god", 4)
generals.ofl3__godzhouyu:addSkills { "ofl3__qinyin", "ofl3__yeyan" }
generals.ofl3__godzhouyu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl3__godzhouyu"] = "神周瑜",
  ["#ofl3__godzhouyu"] = "红莲业火",
  ["illustrator:ofl3__godzhouyu"] = "木美人",

  ["~ofl3__godzhouyu"] = "逝者不死，浴火重生。",
}

generals.ofl2__godguanyu = General:new(extension, "ofl2__godguanyu", "god", 5)
generals.ofl2__godguanyu:addSkills { "ofl2__wushen", "wuhun" }
generals.ofl2__godguanyu.headnote = "ZH066星聚麟阁：神霸虎牢"
Fk:loadTranslationTable{
  ["ofl2__godguanyu"] = "神关羽",
  ["#ofl2__godguanyu"] = "刀炽炼狱",
  ["illustrator:ofl2__godguanyu"] = "秋呆呆",

  ["$wuhun_ofl2__godguanyu1"] = "还我头来！",
  ["$wuhun_ofl2__godguanyu2"] = "不杀此人，何以雪恨？",
  ["~ofl2__godguanyu"] = "夙愿已了，魂归地府。",
}

generals.ofl2__liubei = General:new(extension, "ofl2__liubei", "shu", 5)
generals.ofl2__liubei:addSkills { "ofl__jiange", "ofl__jianming", "ofl__jinmo" }
generals.ofl2__liubei.headnote = "ZH067琳琅万象：魔踞桃园"
Fk:loadTranslationTable{
  ["ofl2__liubei"] = "刘备",
  ["#ofl2__liubei"] = "太虚幻魇",
  ["illustrator:ofl2__liubei"] = "深圳枭瞳",
}

generals.ofl2__zhangfei = General:new(extension, "ofl2__zhangfei", "shu", 5)
generals.ofl2__zhangfei:addSkills { "ofl__paoxiao", "ofl__xuhe", "ofl__jinmo" }
generals.ofl2__zhangfei.headnote = "ZH067琳琅万象：魔踞桃园"
Fk:loadTranslationTable{
  ["ofl2__zhangfei"] = "张飞",
  ["#ofl2__zhangfei"] = "太虚幻魇",
  ["illustrator:ofl2__zhangfei"] = "深圳枭瞳",
}

generals.ofl__goddiaochan = General:new(extension, "ofl__goddiaochan", "god", 3, 3, General.Female)
generals.ofl__goddiaochan:addSkills { "meihun", "ofl__huoxin" }
generals.ofl__goddiaochan.headnote = "S5021T神话再临典藏版"
Fk:loadTranslationTable{
  ["ofl__goddiaochan"] = "神貂蝉",
  ["#ofl__goddiaochan"] = "三界若空华",
  ["illustrator:ofl__goddiaochan"] = "鬼宿一",
}

generals.ofl6__lvbu = General:new(extension, "ofl6__lvbu", "qun", 4)
generals.ofl6__lvbu:addSkills { "ofl__duoqi", "ofl__kuangmo", "ofl__gangquan" }
generals.ofl6__lvbu.headnote = "S12002烈焰爆拳"
Fk:loadTranslationTable{
  ["ofl6__lvbu"] = "魔吕布",
  ["#ofl6__lvbu"] = "雷勘火折",
  ["illustrator:ofl6__lvbu"] = "Ryh_冉",

  ["~ofl6__lvbu"] = "此身泯灭，亦为鬼雄。",
}

generals.ofl__diaochan = General:new(extension, "ofl__diaochan", "qun", 3, 3, General.Female)
generals.ofl__diaochan:addSkills { "ofl__huanhuo", "ofl__qingshic" }
generals.ofl__diaochan.headnote = "S12002烈焰爆拳"
Fk:loadTranslationTable{
  ["ofl__diaochan"] = "魔貂蝉",
  ["#ofl__diaochan"] = "幻梦惑心",
  ["illustrator:ofl__diaochan"] = "鬼宿一",

  ["~ofl__diaochan"] = "王权霸业早作土，千秋万岁皆颂我。",
}

generals.ofl__kongshu = General:new(extension, "ofl__kongshu", "qun", 3, 3, General.Female)
generals.ofl__kongshu:addSkills { "ofl__leiluan", "ofl__fuchao" }
generals.ofl__kongshu.headnote = "S12002烈焰爆拳"
Fk:loadTranslationTable{
  ["ofl__kongshu"] = "孔淑",
  ["#ofl__kongshu"] = "寄在璺",

  ["~ofl__kongshu"] = "下完这盘棋，我兄妹便随你去。",
}

generals.ofl_le__godweiyan = General:new(extension, "ofl_le__godweiyan", "god", 4, 7)
generals.ofl_le__godweiyan:addSkills { "ofl__jimou", "ofl__yuxue", "ofl__kuifa" }
generals.ofl_le__godweiyan.headnote = "ZH079神魔传：第一弹"
Fk:loadTranslationTable {
  ["ofl_le__godweiyan"] = "神魏延",
  ["#ofl_le__godweiyan"] = "子午创世神",
  ["illustrator:ofl_le__godweiyan"] = "曲夜雀",
}

generals.ofl_dle__godweiyan = General:new(extension, "ofl_dle__godweiyan", "evil", 2)
generals.ofl_dle__godweiyan:addSkills { "ofl__nimou", "ofl__kexue", "ofl__jiefa" }
generals.ofl_dle__godweiyan.headnote = "ZH079神魔传：第一弹"
generals.ofl_dle__godweiyan.shield = 4
Fk:loadTranslationTable {
  ["ofl_dle__godweiyan"] = "魔魏延",
  ["#ofl_dle__godweiyan"] = "戾骨噬汉魔",
  ["illustrator:ofl_dle__godweiyan"] = "荆芥",
}

generals.ofl__yuzhenzi = General:new(extension, "ofl__yuzhenzi", "qun", 3)
generals.ofl__yuzhenzi:addSkills { "ofl__huajing", "ofl__tianshou" }
generals.ofl__yuzhenzi.headnote = "S2113隐世奇锋"
Fk:loadTranslationTable {
  ["ofl__yuzhenzi"] = "玉真子",
  ["#ofl__yuzhenzi"] = "神功天授",
  ["illustrator:ofl__yuzhenzi"] = "豆包",
}

generals.ofl2__godcaocao = General:new(extension, "ofl2__godcaocao", "god", 3)
generals.ofl2__godcaocao:addSkills { "ofl__guixin", "ofl__shenzun", "ofl__feiying" }
generals.ofl2__godcaocao.headnote = "ZH086神尊临世：第一弹"
Fk:loadTranslationTable {
  ["ofl2__godcaocao"] = "神曹操",
  ["#ofl2__godcaocao"] = "超世之英杰",
  ["illustrator:ofl2__godcaocao"] = "一串糖葫芦",
}

generals.ofl2__godlvbu = General:new(extension, "ofl2__godlvbu", "god", 5)
generals.ofl2__godlvbu:addSkills { "kuangbao", "ofl__wumou", "ofl__wuqian", "ofl__shenfen" }
generals.ofl2__godlvbu.headnote = "ZH109星聚麟阁：赤焰回天"
Fk:loadTranslationTable {
  ["ofl2__godlvbu"] = "神吕布",
  ["#ofl2__godlvbu"] = "戾火浮屠",
  ["illustrator:ofl2__godlvbu"] = "Lin浓浓",
}

generals.ofl3__godcaocao = General:new(extension, "ofl3__godcaocao", "god", 3)
generals.ofl3__godcaocao:addSkills { "ofl2__guixin", "feiying" }
generals.ofl3__godcaocao.headnote = "ZH109星聚麟阁：赤焰回天"
Fk:loadTranslationTable {
  ["ofl3__godcaocao"] = "神曹操",
  ["#ofl3__godcaocao"] = "一统江山",
  ["illustrator:ofl3__godcaocao"] = "ok",
}

generals.ofl2__godsimayi = General:new(extension, "ofl2__godsimayi", "god", 4)
generals.ofl2__godsimayi:addSkills { "renjie", "ofl__baiyin", "lianpo" }
generals.ofl2__godsimayi.headnote = "ZH109星聚麟阁：赤焰回天"
Fk:loadTranslationTable {
  ["ofl2__godsimayi"] = "神司马懿",
  ["#ofl2__godsimayi"] = "三狼吞魏",
  ["illustrator:ofl2__godsimayi"] = "绘聚艺堂",
}

generals.ofl__godzhaoyun = General:new(extension, "ofl__godzhaoyun", "god", 2)
generals.ofl__godzhaoyun:addSkills { "ofl__juejing", "ofl__longhun" }
generals.ofl__godzhaoyun.headnote = "ZH109星聚麟阁：赤焰回天"
Fk:loadTranslationTable {
  ["ofl__godzhaoyun"] = "神赵云",
  ["#ofl__godzhaoyun"] = "鳞振九霄",
  ["illustrator:ofl__godzhaoyun"] = "无鳏",
}

generals.ofl__godsunce = General:new(extension, "ofl__godsunce", "evil", 6)
generals.ofl__godsunce.subkingdom = "god"
generals.ofl__godsunce:addSkills { "ofl__xiaoyang", "ofl__linyuan" }
generals.ofl__godsunce.headnote = "ZH102魔神争霸：第一弹"
Fk:loadTranslationTable {
  ["ofl__godsunce"] = "魔神孙策",
  ["#ofl__godsunce"] = "一身纳魔",
  ["illustrator:ofl__godsunce"] = "荆芥",

  ["ofl__xiaoyang"] = "枭扬",
  [":ofl__xiaoyang"] = "锁定技，你的出牌阶段：只能使用一张【杀】；你失去一张牌后可以摸一张牌。",
}

generals.ofl_le__godsunce = General:new(extension, "ofl_le__godsunce", "god", 1, 6)
generals.ofl_le__godsunce:addSkills { "ofl__fuqing", "ofl__chengrui" }
generals.ofl_le__godsunce.headnote = "ZH102魔神争霸：第一弹"
generals.ofl_le__godsunce.hidden = true
Fk:loadTranslationTable {
  ["ofl_le__godsunce"] = "神孙策",
  ["#ofl_le__godsunce"] = "江左霸神",
  ["illustrator:ofl_le__godsunce"] = "荆芥",
}

generals.ofl_dle__godsunce = General:new(extension, "ofl_dle__godsunce", "evil", 6)
generals.ofl_dle__godsunce:addSkills { "ofl__kuangfei", "ofl__aodou", "ofl__bifengs" }
generals.ofl_dle__godsunce.headnote = "ZH102魔神争霸：第一弹"
generals.ofl_dle__godsunce.hidden = true
Fk:loadTranslationTable {
  ["ofl_dle__godsunce"] = "魔孙策",
  ["#ofl_dle__godsunce"] = "狂心枭魔",
  ["illustrator:ofl_dle__godsunce"] = "荆芥",
}

generals.ofl_evil__caozhi = General:new(extension, "ofl_evil__caozhi", "evil", 3)
generals.ofl_evil__caozhi:addSkills { "ofl_evil__mingdiao", "ofl_evil__jiushi" }
generals.ofl_evil__caozhi.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__caozhi"] = "魔曹植",
  ["#ofl_evil__caozhi"] = "九斗之才",
}

generals.ofl_evil__yujin = General:new(extension, "ofl_evil__yujin", "evil", 5)
generals.ofl_evil__yujin:addSkills { "ofl_evil__youjun" }
generals.ofl_evil__yujin.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__yujin"] = "魔于禁",
  ["#ofl_evil__yujin"] = "魔暴坚垒",
}

generals.ofl_evil__zhangchunhua = General:new(extension, "ofl_evil__zhangchunhua", "evil", 3, 3, General.Female)
generals.ofl_evil__zhangchunhua:addSkills { "jueqing", "ofl_evil__shiwang" }
generals.ofl_evil__zhangchunhua.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__zhangchunhua"] = "魔张春华",
  ["#ofl_evil__zhangchunhua"] = "冷血魔后",
}

generals.ofl_evil__fazheng = General:new(extension, "ofl_evil__fazheng", "evil", 3)
generals.ofl_evil__fazheng:addSkills { "ofl_evil__niechou", "nos__xuanhuo" }
generals.ofl_evil__fazheng.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__fazheng"] = "魔法正",
  ["#ofl_evil__fazheng"] = "蜀汉的狞魂",
}

generals.ofl_evil__masu = General:new(extension, "ofl_evil__masu", "evil", 3)
generals.ofl_evil__masu:addSkills { "ofl_evil__xiechen", "zhiman" }
generals.ofl_evil__masu.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__masu"] = "魔马谡",
  ["#ofl_evil__masu"] = "军略之邪器",
}

generals.ofl_evil__lingtong = General:new(extension, "ofl_evil__lingtong", "evil", 4)
generals.ofl_evil__lingtong:addSkills { "ofl_evil__woliu" }
generals.ofl_evil__lingtong.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__lingtong"] = "魔凌统",
  ["#ofl_evil__lingtong"] = "浊情镇胆",
}

generals.ofl_evil__wuguotai = General:new(extension, "ofl_evil__wuguotai", "evil", 3, 3, General.Female)
generals.ofl_evil__wuguotai:addSkills { "ofl_evil__ganlin", "buyi" }
generals.ofl_evil__wuguotai.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__wuguotai"] = "魔吴国太",
  ["#ofl_evil__wuguotai"] = "武烈魔后",
}

generals.ofl_evil__xunyou = General:new(extension, "ofl_evil__xunyou", "evil", 3)
generals.ofl_evil__xunyou:addSkills { "qice", "ofl_evil__yongqie" }
generals.ofl_evil__xunyou.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__xunyou"] = "魔荀攸",
  ["#ofl_evil__xunyou"] = "曹魏的谋煞",
}

generals.ofl_evil__caozhang = General:new(extension, "ofl_evil__caozhang", "evil", 4)
generals.ofl_evil__caozhang:addSkills { "ofl_evil__liben" }
generals.ofl_evil__caozhang.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__caozhang"] = "魔曹彰",
  ["#ofl_evil__caozhang"] = "狂须儿",
}

generals.ofl_evil__wangyi = General:new(extension, "ofl_evil__wangyi", "evil", 3, 3, General.Female)
generals.ofl_evil__wangyi:addSkills { "nos__zhenlie", "ofl_evil__guimou" }
generals.ofl_evil__wangyi.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__wangyi"] = "魔王异",
  ["#ofl_evil__wangyi"] = "决意的妖姬",
}

generals.ofl_evil__madai = General:new(extension, "ofl_evil__madai", "evil", 4)
generals.ofl_evil__madai:addSkills { "ofl_evil__anshou", "mashu" }
generals.ofl_evil__madai.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__madai"] = "魔马岱",
  ["#ofl_evil__madai"] = "堕劫失命",
}

generals.ofl_evil__liaohua = General:new(extension, "ofl_evil__liaohua", "evil", 4)
generals.ofl_evil__liaohua:addSkills { "ofl_evil__qushou", "ofl_evil__guili" }
generals.ofl_evil__liaohua.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__liaohua"] = "魔廖化",
  ["#ofl_evil__liaohua"] = "历尽劫波",
}

generals.ofl_evil__guanxingzhangbao = General:new(extension, "ofl_evil__guanxingzhangbao", "evil", 4)
generals.ofl_evil__guanxingzhangbao:addSkills { "ofl_evil__minghun" }
generals.ofl_evil__guanxingzhangbao.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__guanxingzhangbao"] = "魔关兴张苞",
  ["#ofl_evil__guanxingzhangbao"] = "将门魔裔",
}

generals.ofl_evil__chengpu = General:new(extension, "ofl_evil__chengpu", "evil", 4)
generals.ofl_evil__chengpu:addSkills { "ofl_evil__shayan", "ofl_evil__chunlao" }
generals.ofl_evil__chengpu.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__chengpu"] = "魔程普",
  ["#ofl_evil__chengpu"] = "三劫魔将",
}

generals.ofl_evil__bulianshi = General:new(extension, "ofl_evil__bulianshi", "evil", 3, 3, General.Female)
generals.ofl_evil__bulianshi:addSkills { "ofl_evil__mingfu", "zhuiyi" }
generals.ofl_evil__bulianshi.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__bulianshi"] = "魔步练师",
  ["#ofl_evil__bulianshi"] = "无冕魔后",
}

generals.ofl_evil__handang = General:new(extension, "ofl_evil__handang", "evil", 4)
generals.ofl_evil__handang:addSkills { "gongqi", "ofl_evil__wangduan" }
generals.ofl_evil__handang.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__handang"] = "魔韩当",
  ["#ofl_evil__handang"] = "冥墟侯",
}

generals.ofl_evil__guohuai = General:new(extension, "ofl_evil__guohuai", "evil", 5)
generals.ofl_evil__guohuai:addSkills { "ofl_evil__jince" }
generals.ofl_evil__guohuai.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__guohuai"] = "魔郭淮",
  ["#ofl_evil__guohuai"] = "幽询魔域",
}

generals.ofl_evil__manchong = General:new(extension, "ofl_evil__manchong", "evil", 3)
generals.ofl_evil__manchong:addSkills { "ofl_evil__zhengui", "yuce" }
generals.ofl_evil__manchong.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__manchong"] = "魔满宠",
  ["#ofl_evil__manchong"] = "邪律诡策",
}

generals.ofl_evil__guanping = General:new(extension, "ofl_evil__guanping", "evil", 4)
generals.ofl_evil__guanping:addSkills { "ofl_evil__yanxiao" }
generals.ofl_evil__guanping.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__guanping"] = "魔关平",
  ["#ofl_evil__guanping"] = "鬼神魔嗣",
}

generals.ofl_evil__jianyong = General:new(extension, "ofl_evil__jianyong", "evil", 3)
generals.ofl_evil__jianyong:addSkills { "ofl_evil__yaoci", "zongshij" }
generals.ofl_evil__jianyong.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__jianyong"] = "魔简雍",
  ["#ofl_evil__jianyong"] = "魑言妄论",
}

generals.ofl_evil__liufeng = General:new(extension, "ofl_evil__liufeng", "evil", 4)
generals.ofl_evil__liufeng:addSkills { "ofl_evil__nieyi" }
generals.ofl_evil__liufeng.headnote = "ZH121神尊临世：第二弹"
Fk:loadTranslationTable {
  ["ofl_evil__liufeng"] = "魔刘封",
  ["#ofl_evil__liufeng"] = "驭煞之殇",
}

generals.ofl_le__godpangtong = General:new(extension, "ofl_le__godpangtong", "god", 9)
generals.ofl_le__godpangtong:addSkills { "ofl__yinyan", "ofl__luanqi", "ofl__lianjue" }
generals.ofl_le__godpangtong.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl_le__godpangtong"] = "神庞统",
  ["#ofl_le__godpangtong"] = "仁神凤卫",
  ["illustrator:ofl_le__godpangtong"] = "张油菜",
}

generals.ofl_dle__godpangtong = General:new(extension, "ofl_dle__godpangtong", "evil", 3, 9)
generals.ofl_dle__godpangtong:addSkills { "ofl2__ranjin", "ofl__fengxip", "ofl__yinfen" }
generals.ofl_dle__godpangtong.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl_dle__godpangtong"] = "魔庞统",
  ["#ofl_dle__godpangtong"] = "焚星凤鸣",
  ["illustrator:ofl_dle__godpangtong"] = "张油菜",
}

generals.ofl__godliubei = General:new(extension, "ofl__godliubei", "god", 6)
generals.ofl__godliubei:addSkills { "ofl__longnu", "ofl__jieying" }
generals.ofl__godliubei.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl__godliubei"] = "神刘备",
  ["#ofl__godliubei"] = "昭烈怒火",
  ["illustrator:ofl__godliubei"] = "XXX",

  ["~ofl__godliubei"] = "鹡鸰在原，来生再聚。",
}

generals.ofl__godluxun = General:new(extension, "ofl__godluxun", "god", 4)
generals.ofl__godluxun:addSkills { "junlue", "ofl__cuike", "ofl__zhanhuo" }
generals.ofl__godluxun.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl__godluxun"] = "神陆逊",
  ["#ofl__godluxun"] = "绽火烽威",
  ["illustrator:ofl__godluxun"] = "第七个桔子",

  ["$ofl__cuike_ofl__godluxun1"] = "催谷幽云静，克敌千里间。",
  ["$ofl__cuike_ofl__godluxun2"] = "击鼓摧克，士气燃燃。",
  ["~ofl__godluxun"] = "这烈焰，终究还是被熄灭了。",
}

generals.ofl2__godzhangliao = General:new(extension, "ofl2__godzhangliao", "god", 4)
generals.ofl2__godzhangliao:addSkills { "ofl__duorui", "ofl2__zhiti" }
generals.ofl2__godzhangliao.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl2__godzhangliao"] = "神张辽",
  ["#ofl2__godzhangliao"] = "威震江东",
  ["illustrator:ofl2__godzhangliao"] = "大鬼",

  ["~ofl2__godzhangliao"] = "不擒碧眼儿，岂能罢休？",
}

generals.ofl__godganning = General:new(extension, "ofl__godganning", "god", 3, 6)
generals.ofl__godganning:addSkills { "ofl__poxi", "ofl__jieyingg" }
generals.ofl__godganning.headnote = "ZH119星聚麟阁：焚星凤鸣"
Fk:loadTranslationTable {
  ["ofl__godganning"] = "神甘宁",
  ["#ofl__godganning"] = "战破无间",
  ["illustrator:ofl__godganning"] = "M云涯",

  ["!ofl__godganning"] = "敕封昭毅灵显，永镇江表吴疆！",
  ["~ofl__godganning"] = "万鸦为魂引，神归天煞星……",
}

return extension
