local extension = Package:new("wangzhan")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/wangzhan/skills")

Fk:loadTranslationTable{
  ["wangzhan"] = "王者之战",
  ["wzzz"] = "王战",
  ["wzzz2"] = "王战",
}

General:new(extension, "wzzz__liubei", "shu", 4):addSkills { "wzzz__rende", "wzzz__renwang", "wzzz__jijiang", "wzzz__shouyue" }
Fk:loadTranslationTable{
  ["wzzz__liubei"] = "刘备",
  ["#wzzz__liubei"] = "乱世的枭雄",
  ["illustrator:wzzz__liubei"] = "凡果",

  ["~wzzz__liubei"] = "蜀汉重任，丞相请多担待……",
}

General:new(extension, "wzzz__liushan", "shu", 3):addSkills { "xiangle", "m_ex__fangquan", "ol_ex__ruoyu" }
Fk:loadTranslationTable{
  ["wzzz__liushan"] = "刘禅",
  ["#wzzz__liushan"] = "乐不思蜀",
  ["illustrator:wzzz__liushan"] = "魔豆小P",

  ["$xiangle_wzzz__liushan1"] = "此间乐，不思蜀。",
  ["$xiangle_wzzz__liushan2"] = "退朝，退朝。",
  ["$m_ex__fangquan_wzzz__liushan1"] = "嘿嘿嘿，有劳爱卿了。",
  ["$m_ex__fangquan_wzzz__liushan2"] = "嘿嘿嘿，我去玩咯。",
  ["$ol_ex__ruoyu_wzzz__liushan1"] = "我笑他人看不穿。",
  ["$ol_ex__ruoyu_wzzz__liushan2"] = "哼！你才是真傻。",
  ["$ol_ex__jijiang_wzzz__liushan1"] = "怎么办？怎么办呀？",
  ["$ol_ex__jijiang_wzzz__liushan2"] = "来人？来人？",
  ["~wzzz__liushan"] = "吓死我了。",
}

General:new(extension, "wzzz__caocao", "wei", 4):addSkills { "shuzhi", "wzzz__jianxiong", "wzzz__qingzheng", "ol_ex__hujia" }
Fk:loadTranslationTable{
  ["wzzz__caocao"] = "曹操",
  ["#wzzz__caocao"] = "魏武帝",
  ["illustrator:wzzz__caocao"] = "凡果",

  ["~wzzz__caocao"] = "心常叹怨，戚戚多悲……",
}

General:new(extension, "wzzz__sunquan", "wu", 4):addSkills { "ex__zhiheng", "wzzz__jiuyuan", "wzzz__tongye" }
Fk:loadTranslationTable{
  ["wzzz__sunquan"] = "孙权",
  ["#wzzz__sunquan"] = "年轻的贤君",
  ["illustrator:wzzz__sunquan"] = "凡果",

  ["$ex__zhiheng_wzzz__sunquan1"] = "三思而行，游刃有余。",
  ["$ex__zhiheng_wzzz__sunquan2"] = "制衡联合，稳而不乱。",
  ["~wzzz__sunquan"] = "哥哥，汝之所托我尽力了……",
}

General:new(extension, "wzzz__sunjian", "wu", 4, 5):addSkills { "yinghun", "wzzz__wulie", "wzzz__polus" }
Fk:loadTranslationTable{
  ["wzzz__sunjian"] = "孙坚",
  ["#wzzz__sunjian"] = "武烈帝",
  ["illustrator:wzzz__sunjian"] = "凡果",

  ["~wzzz__sunjian"] = "若违此誓，某必为万箭穿心……",
}

General:new(extension, "wzzz__sunce", "wu", 4):addSkills { "wzzz__jiang", "ol_ex__hunzi", "ol_ex__zhiba" }
Fk:loadTranslationTable{
  ["wzzz__sunce"] = "孙策",
  ["#wzzz__sunce"] = "江东小霸王",
  ["illustrator:wzzz__sunce"] = "李敏然",

  ["$ex__yingzi_wzzz__sunce1"] = "得公瑾辅助，策必当一战！",
  ["$ex__yingzi_wzzz__sunce2"] = "公瑾在此，此战无忧！",
  ["$yinghun_wzzz__sunce1"] = "东吴繁盛，望父亲可知。",
  ["$yinghun_wzzz__sunce2"] = "父亲，吾定不负你期望！",
  ["~wzzz__sunce"] = "汝等，怎能受于吉蛊惑？",
}

General:new(extension, "wzzz__sunhao", "wu", 5):addSkills { "wzzz__canshi", "ty__chouhai", "wzzz__guiming" }
Fk:loadTranslationTable{
  ["wzzz__sunhao"] = "孙皓",
  ["#wzzz__sunhao"] = "时日曷丧",
  ["illustrator:wzzz__sunhao"] = "LiuHeng",

  ["~wzzz__sunhao"] = "命啊！命！",
}

General(extension, "wzzz__liuxie", "qun", 3):addSkills { "mizhao", "wzzz__tianming", "wzzz__zhuiting" }
Fk:loadTranslationTable{
  ["wzzz__liuxie"] = "刘协",
  ["#wzzz__liuxie"] = "真命天子",
  ["illustrator:wzzz__liuxie"] = "LiuHeng",

  ["~wzzz__liuxie"] = "为什么，不把复兴汉室的权力交给我……",
}

General:new(extension, "wzzz__sunliang", "wu", 3):addSkills { "mini__kuizhu", "wzzz__chezheng", "ol__lijun" }
Fk:loadTranslationTable{
  ["wzzz__sunliang"] = "孙亮",
  ["#wzzz__sunliang"] = "寒江枯木",
  ["illustrator:wzzz__sunliang"] = "Thinking",

  ["$mini__kuizhu_wzzz__sunliang1"] = "孤若贪生怕死，何时得诛逆臣！",
  ["$mini__kuizhu_wzzz__sunliang2"] = "许以厚利，尽收其心。",
  ["$ol__lijun_wzzz__sunliang1"] = "整兵备战，以得犒军！",
  ["$ol__lijun_wzzz__sunliang2"] = "唯才是用，能立百胜之师。",
  ["~wzzz__sunliang"] = "密谋败落，谣言四起，社稷欲亡……",
}

General:new(extension, "wzzz__dongzhuo", "qun", 8):addSkills { "wzzz__jiuchi", "roulin", "benghuai", "wzzz__baonue" }
Fk:loadTranslationTable{
  ["wzzz__dongzhuo"] = "董卓",
  ["#wzzz__dongzhuo"] = "魔王",
  ["illustrator:wzzz__dongzhuo"] = "Zero",

  ["$roulin_wzzz__dongzhuo1"] = "对面的女孩看过来，诶嘿嘿嘿嘿嘿……",
  ["$roulin_wzzz__dongzhuo2"] = "漂亮的姑娘，都是我的！",
  ["$benghuai_wzzz__dongzhuo1"] = "我还要更多，更多！",
  ["$benghuai_wzzz__dongzhuo2"] = "酒池肉林，其乐无穷，哈哈哈哈……",
  ["~wzzz__dongzhuo"] = "奉先，你……",
}

General:new(extension, "wzzz__mateng", "qun", 4):addSkills { "wzzz__mashu", "os__xiongzheng", "os__luannian" }
Fk:loadTranslationTable{
  ["wzzz__mateng"] = "马腾",
  ["#wzzz__mateng"] = "驰骋西陲",
  ["illustrator:wzzz__mateng"] = "游江",

  ["~wzzz__mateng"] = "皇叔，剩下的就靠你了……",
}

General:new(extension, "wzzz__zhangjiao", "qun", 3):addSkills { "wzzz__leiji", "ol_ex__guidao", "wzzz__huangtian" }
Fk:loadTranslationTable{
  ["wzzz__zhangjiao"] = "张角",
  ["#wzzz__zhangjiao"] = "天公将军",
  ["illustrator:wzzz__zhangjiao"] = "云涯",

  ["$ol_ex__guidao_wzzz__zhangjiao1"] = "神鬼之道，凡人不可及！",
  ["$ol_ex__guidao_wzzz__zhangjiao2"] = "鬼道轮回，非大化不可逆之！",
  ["~wzzz__zhangjiao"] = "天书浩渺，不可穷极……",
}

General:new(extension, "wzzz__liubian", "qun", 3):addSkills { "wzzz__shiyuan", "wzzz__dushi", "yuwei" }
Fk:loadTranslationTable{
  ["wzzz__liubian"] = "刘辩",
  ["#wzzz__liubian"] = "弘农怀王",
  ["illustrator:wzzz__liubian"] = "凡果_Make",

  ["~wzzz__liubian"] = "北邙万骑走，难再奉宗庙。",
}

General:new(extension, "wzzz__yuanshao", "qun", 4):addSkills { "wzzz__luanji", "wzzz__xueyi", "wzzz__mengjing" }
Fk:loadTranslationTable{
  ["wzzz__yuanshao"] = "袁绍",
  ["#wzzz__yuanshao"] = "高贵的名门",
  ["illustrator:wzzz__yuanshao"] = "魔奇士",

  ["~wzzz__yuanshao"] = "我袁家，怎么会输！",
}

--曹操× 曹叡× 文聘√ 新服界荀攸× 蒋干√ 典韦√ SP曹仁× 鲁芝× OL朱灵× 陈群√
--OL界李典× 夏侯惇√ 郭嘉√ 司马懿√ 荀彧√ 曹昂√ 张春华√ 徐晃√ 阎柔× 郝昭×
--毛玠√ OL界夏侯渊× 邓艾√ 王基√ 戏志才× 牛金√ OL曹仁× OL郭淮× 曹彰√ 手杀界满宠×
--小程序二蒯× 钟繇× 司马朗√ 手杀崔琰× 钟会√ 王异× 甄姬√ 曹冲√ SP姜维√ 许褚√ 诸葛诞√ 张辽√
General:new(extension, "wzzz__wenpin", "wei", 5):addSkills { "wzzz__jiancheng", "wzzz__zhenwei" }
Fk:loadTranslationTable{
  ["wzzz__wenpin"] = "文聘",
  ["#wzzz__wenpin"] = "坚城宿将",
  ["illustrator:wzzz__wenpin"] = "木美人",
}

General:new(extension, "wzzz__jianggan", "wei", 3):addSkills { "daoshu", "wzzz__weicheng", "wzzz__daizui" }
Fk:loadTranslationTable{
  ["wzzz__jianggan"] = "蒋干",
  ["#wzzz__jianggan"] = "锋镝悬信",
  ["illustrator:wzzz__jianggan"] = "鬼画府",

  ["~wzzz__jianggan"] = "唉，假信害我不浅啊……",
}

General:new(extension, "wzzz__dianwei", "wei", 4):addSkills { "ol_ex__qiangxi", "wzzz__ninge" }
Fk:loadTranslationTable{
  ["wzzz__dianwei"] = "典韦",
  ["#wzzz__dianwei"] = "古之恶来",
  ["illustrator:wzzz__dianwei"] = "铁杵文化",

  ["~wzzz__dianwei"] = "",
}

General:new(extension, "wzzz__chenqun", "wei", 3):addSkills { "wzzz__pindi", "faen" }
Fk:loadTranslationTable{
  ["wzzz__chenqun"] = "陈群",
  ["#wzzz__chenqun"] = "万世臣表",
  ["illustrator:wzzz__chenqun"] = "NOVART",

  ["$faen_wzzz__chenqun1"] = "法为国治，恩点万民。",
  ["$faen_wzzz__chenqun2"] = "恩威并重，方可治国。",
  ["~wzzz__chenqun"] = "功成名就，勿念。",
}

General:new(extension, "wzzz__xiahoudun", "wei", 4):addSkills { "wzzz__ganglie", "wzzz__qingjian" }
Fk:loadTranslationTable{
  ["wzzz__xiahoudun"] = "夏侯惇",
  ["#wzzz__xiahoudun"] = "独眼的罗刹",
  ["illustrator:wzzz__xiahoudun"] = "凡果",

  ["~wzzz__xiahoudun"] = "伤重难治，无力破敌！",
}

General:new(extension, "wzzz__guojia", "wei", 3):addSkills { "tiandu", "wzzz__yiji" }
Fk:loadTranslationTable{
  ["wzzz__guojia"] = "郭嘉",
  ["#wzzz__guojia"] = "早终的先知",
  ["illustrator:wzzz__guojia"] = "秋呆呆",

  ["$tiandu_wzzz__guojia1"] = "天之所归，命之所属。",
  ["$tiandu_wzzz__guojia2"] = "技展宏图，空留天妒。",
  ["~wzzz__guojia"] = "天生我才，何以薄待？",
}

General:new(extension, "wzzz__simayi", "wei", 3):addSkills { "ex__guicai", "wzzz__fankui" }
Fk:loadTranslationTable{
  ["wzzz__simayi"] = "司马懿",
  ["#wzzz__simayi"] = "狼顾之鬼",
  ["illustrator:wzzz__simayi"] = "木美人",

  ["$ex__guicai_wzzz__simayi1"] = "我之诡谋，通天彻地。",
  ["$ex__guicai_wzzz__simayi2"] = "精晓奇谋，诡变万策。",
  ["~wzzz__simayi"] = "命归天狼，乱世终也。",
}

General:new(extension, "wzzz__xunyu", "wei", 3):addSkills { "quhu", "wzzz__jieming" }
Fk:loadTranslationTable{
  ["wzzz__xunyu"] = "荀彧",
  ["#wzzz__xunyu"] = "王佐之才",
  ["illustrator:wzzz__xunyu"] = "NOVART",

  ["$quhu_wzzz__xunyu1"] = "不战而屈敌之兵。",
  ["$quhu_wzzz__xunyu2"] = "静待良机，一击灭敌。",
  ["~wzzz__xunyu"] = "主公，臣下先行一步……",
}

General:new(extension, "wzzz__caoang", "wei", 4):addSkills { "kangkai", "wzzz__sheshen" }
Fk:loadTranslationTable{
  ["wzzz__caoang"] = "曹昂",
  ["#wzzz__caoang"] = "取义成仁",
  ["illustrator:wzzz__caoang"] = "错落宇宙",

  ["$kangkai_wzzz__caoang1"] = "来，这口刀，借给你使！",
  ["$kangkai_wzzz__caoang2"] = "有我在，谁也休想踏过这道门！",
  ["~wzzz__caoang"] = "忠孝两全，此生足矣……",
}

General:new(extension, "wzzz__zhangchunhua", "wei", 3, 3, General.Female):addSkills { "ty_ex__jueqing", "shangshi", "wzzz__jianmie" }
Fk:loadTranslationTable{
  ["wzzz__zhangchunhua"] = "张春华",
  ["#wzzz__zhangchunhua"] = "冷血皇后",
  ["illustrator:wzzz__zhangchunhua"] = "木美人",

  ["$ty_ex__jueqing_wzzz__zhangchunhua1"] = "博弈此生，终至无情。",
  ["$ty_ex__jueqing_wzzz__zhangchunhua2"] = "此情已逝，故来决绝！",
  ["$jueqing_wzzz__zhangchunhua1"] = "博弈此生，终至无情。",
  ["$jueqing_wzzz__zhangchunhua2"] = "此情已逝，故来决绝！",
  ["$shangshi_wzzz__zhangchunhua1"] = "情随伤而逝，恨随痛而至！",
  ["$shangshi_wzzz__zhangchunhua2"] = "春华已老红颜去，此恨绵绵无绝期！",
  ["~wzzz__zhangchunhua"] = "不怕花容去，只怕情难续。",
}

General:new(extension, "wzzz__xuhuang", "wei", 4):addSkills { "wzzz__duanliang", "wzzz__jiezi" }
Fk:loadTranslationTable{
  ["wzzz__xuhuang"] = "徐晃",
  ["#wzzz__xuhuang"] = "周亚夫之风",
  ["illustrator:wzzz__xuhuang"] = "Tuu.",

  ["~wzzz__xuhuang"] = "一顿不吃饿得慌。",
}

General:new(extension, "wzzz__maojie", "wei", 3):addSkills { "bingqing", "wzzz__fengying" }
Fk:loadTranslationTable{
  ["wzzz__maojie"] = "毛玠",
  ["#wzzz__maojie"] = "清公素履",
  ["illustrator:wzzz__maojie"] = "东营多巴",

  ["$bingqing_wzzz__maojie1"] = "以俭率之，其人自治！",
  ["$bingqing_wzzz__maojie2"] = "唯才是举，不论亲疏！",
  ["~wzzz__maojie"] = "说臣此言，必有征要……",
}

General:new(extension, "wzzz__dengai", "wei", 4):addSkills { "wzzz__tuntian", "zaoxian" }
Fk:loadTranslationTable{
  ["wzzz__dengai"] = "邓艾",
  ["#wzzz__dengai"] = "矫然的壮士",
  ["illustrator:wzzz__dengai"] = "张帅",

  ["$zaoxian_wzzz__dengai1"] = "不入虎穴，焉得虎子！",
  ["$zaoxian_wzzz__dengai2"] = "险路已过，全力冲锋！",
  ["$jixi_wzzz__dengai1"] = "千里奔袭，毕其功于一役！",
  ["$jixi_wzzz__dengai2"] = "敌军败象已露，冲啊！",
  ["~wzzz__dengai"] = "何故……杀我……",
}

General:new(extension, "wzzz__wangji", "wei", 3):addSkills { "wzzz__qizhi", "wzzz__jinqu" }
Fk:loadTranslationTable{
  ["wzzz__wangji"] = "王基",
  ["#wzzz__wangji"] = "经行合一",
  ["illustrator:wzzz__wangji"] = "depp",

  ["~wzzz__wangji"] = "呃，心急吃不了热豆腐啊……",
}

General:new(extension, "wzzz__niujin", "wei", 4):addSkills { "wzzz__cuorui", "wzzz__liewei" }
Fk:loadTranslationTable{
  ["wzzz__niujin"] = "牛金",
  ["#wzzz__niujin"] = "独进的兵胆",
  ["illustrator:wzzz__niujin"] = "青骑士",

  ["~wzzz__niujin"] = "这包围圈太厚，老牛，尽力了……",
}

General:new(extension, "wzzz__caozhang", "wei", 4):addSkills { "wzzz__jiangchi" }
Fk:loadTranslationTable{
  ["wzzz__caozhang"] = "曹彰",
  ["#wzzz__caozhang"] = "黄须儿",
  ["illustrator:wzzz__caozhang"] = "四零玖",

  ["~wzzz__caozhang"] = "乌枣再毒，亦不如人心……",
}

General:new(extension, "wzzz__simalang", "wei", 3):addSkills { "wzzz__junbing", "ty_ex__quji" }
Fk:loadTranslationTable{
  ["wzzz__simalang"] = "司马朗",
  ["#wzzz__simalang"] = "再世神农",
  ["illustrator:wzzz__simalang"] = "花弟",

  ["$ty_ex__quji_wzzz__simalang1"] = "这点小痛，算不得什么。",
  ["$ty_ex__quji_wzzz__simalang2"] = "蒙主厚恩，自当待兵如子。",
  ["~wzzz__simalang"] = "可怜我救民未效，亦不能自救。",
}

General:new(extension, "wzzz__zhonghui", "wei", 4):addSkills { "wzzz__quanji", "wzzz__zili" }
Fk:loadTranslationTable{
  ["wzzz__zhonghui"] = "钟会",
  ["#wzzz__zhonghui"] = "桀骜的野心家",
  ["illustrator:wzzz__zhonghui"] = "鬼画府",

  ["$paiyi_wzzz__zhonghui1"] = "铲除异己，方可酣睡！",
  ["$paiyi_wzzz__zhonghui2"] = "党同伐异，决不姑息！",
  ["~wzzz__zhonghui"] = "不学陶朱法，游魂归故乡！",
}

General:new(extension, "wzzz__zhenji", "wei", 3, 3, General.Female):addSkills { "wzzz__luoshen", "qingguo" }
Fk:loadTranslationTable{
  ["wzzz__zhenji"] = "甄姬",
  ["#wzzz__zhenji"] = "薄幸的美人",
  ["illustrator:wzzz__zhenji"] = "StLuthien露露露",

  ["$qingguo_wzzz__zhenji1"] = "芙蓉不及伊人颜，洛神姗姗珠翠香。",
  ["$qingguo_wzzz__zhenji2"] = "华容婀娜，笑颜花绽。",
  ["~wzzz__zhenji"] = "洛水点绛，潇潇雨。",
}

General:new(extension, "wzzz__caochong", "wei", 3):addSkills { "wzzz__chengxiang", "renxin" }
Fk:loadTranslationTable{
  ["wzzz__caochong"] = "曹冲",
  ["#wzzz__caochong"] = "仁爱的神童",
  ["illustrator:wzzz__caochong"] = "君桓文化",

  ["$renxin_wzzz__caochong1"] = "待三日中，然后自归。",
  ["$renxin_wzzz__caochong2"] = "王者仁心，尚性善之本。",
  ["~wzzz__caochong"] = "性慧早夭，为之奈何？",
}

General:new(extension, "wzzz__jiangwei", "wei", 4):addSkills { "wzzz__kunfen", "wzzz__fengliang" }
Fk:loadTranslationTable{
  ["wzzz__jiangwei"] = "姜维",
  ["#wzzz__jiangwei"] = "幼麒",
  ["illustrator:wzzz__jiangwei"] = "鬼画府",

  ["~wzzz__jiangwei"] = "伯约已尽力而为，奈何大汉，国运衰微……",
}

General:new(extension, "wzzz__xuchu", "wei", 4):addSkills { "wzzz__luoyi", "wzzz__xiechan" }
Fk:loadTranslationTable{
  ["wzzz__xuchu"] = "许褚",
  ["#wzzz__xuchu"] = "虎痴",
  ["illustrator:wzzz__xuchu"] = "F.源",

  ["~wzzz__xuchu"] = "冷……好冷啊……",
}

General:new(extension, "wzzz__zhugedan", "wei", 4):addSkills { "wzzz__gongao", "wzzz__juyi" }
Fk:loadTranslationTable{
  ["wzzz__zhugedan"] = "诸葛诞",
  ["#wzzz__zhugedan"] = "薤露蒿里",
  ["illustrator:wzzz__zhugedan"] = "zoo",

  ["$benghuai_wzzz__zhugedan"] = "粮草短缺，吴援何在？",
  ["~wzzz__zhugedan"] = "终不敌，司马氏！",
}

General:new(extension, "wzzz__zhangliao", "wei", 4):addSkills { "wzzz__tuxi" }
Fk:loadTranslationTable{
  ["wzzz__zhangliao"] = "张辽",
  ["#wzzz__zhangliao"] = "前将军",
  ["illustrator:wzzz__zhangliao"] = "YanBai",

  ["~wzzz__zhangliao"] = "吾当战死沙场，怎可病卧榻上。",
}

--诸葛亮√ 马超√ 新服界关平× 张松√ 傅肜× 糜夫人√ 关银屏√ OL张翼× 卧龙√ 胡金定√
--黄皓√ 关羽√ 夏侯氏√ 夏侯霸√ 吴懿√ 糜竺√ 沙摩柯× 桃园挽歌黄忠× 诸葛瞻× 秦宓×
--祝融√ 张星彩× 黄月英√ 马谡√ 关兴张苞√ 庞统√ 马良√ 谯周× 法正× 王平×
--张飞√ 董允√ OL界姜维× 手杀张翼× 新服界刘封× 魏延√ 刘谌√ 黄权√ 刘禅× 刘备×

General:new(extension, "wzzz__zhugeliang", "shu", 3):addSkills { "wzzz__guanxing", "wzzz__zhitian", "kongcheng" }
Fk:loadTranslationTable{
  ["wzzz__zhugeliang"] = "诸葛亮",
  ["#wzzz__zhugeliang"] = "迟暮的丞相",
  ["illustrator:wzzz__zhugeliang"] = "鬼画府",
}

General:new(extension, "wzzz__machao", "shu", 4):addSkills { "wzzz__mashu", "ex__tieji", "wzzz__jinzi" }
Fk:loadTranslationTable{
  ["wzzz__machao"] = "马超",
  ["#wzzz__machao"] = "一骑当千",
  ["illustrator:wzzz__machao"] = "木美人",

  ["$ex__tieji_wzzz__machao1"] = "铁马金戈，挡无可挡！",
  ["$ex__tieji_wzzz__machao2"] = "整装列队，趁势破敌！",
  ["~wzzz__machao"] = "（马鸣声）",
}

General:new(extension, "wzzz__zhangsong", "shu", 3):addSkills { "wzzz__xiantu", "qiangzhi" }
Fk:loadTranslationTable{
  ["wzzz__zhangsong"] = "张松",
  ["#wzzz__zhangsong"] = "怀璧待凤仪",
  ["illustrator:wzzz__zhangsong"] = "宋其金",

  ["$qiangzhi_wzzz__zhangsong1"] = "娴熟于心，神智于记。",
  ["$qiangzhi_wzzz__zhangsong2"] = "过目成诵，为我所用。",
  ["~wzzz__zhangsong"] = "吾投明主，何罪之有？",
}

General:new(extension, "wzzz__mifuren", "shu", 3, 3, General.Female):addSkills { "mobile__guixiu", "mini__qingyu", "wzzz__cunsi" }
Fk:loadTranslationTable{
  ["wzzz__mifuren"] = "糜夫人",
  ["#wzzz__mifuren"] = "乱世沉香",
  ["illustrator:wzzz__mifuren"] = "木美人",

  ["$mobile__guixiu_wzzz__mifuren1"] = "闺楼独看花月，倚窗顾影自怜。",
  ["$mobile__guixiu_wzzz__mifuren2"] = "闺中女子，亦可秀气英拔。",
  ["~wzzz__mifuren"] = "阿斗被救，妾身……再无牵挂……",
}

General:new(extension, "wzzz__guanyinping", "shu", 3, 3, General.Female):addSkills { "ol__xuehen", "ol__huxiao", "wzzz__wuji" }
Fk:loadTranslationTable{
  ["wzzz__guanyinping"] = "关银屏",
  ["#wzzz__guanyinping"] = "武姬",
  ["illustrator:wzzz__guanyinping"] = "木美人",

  ["$ol__xuehen_wzzz__guanyinping1"] = "血债累累，你，算得清吗！",
  ["$ol__xuehen_wzzz__guanyinping2"] = "就让一切，染上血色吧！",
  ["$ol__huxiao_wzzz__guanyinping1"] = "还没有结束呢！",
  ["$ol__huxiao_wzzz__guanyinping2"] = "愿与父亲，一同闯天下！",
  ["~wzzz__guanyinping"] = "不该让仇恨……蒙蔽了双眼……",
}

General:new(extension, "wzzz__wolong", "shu", 3):addSkills { "wzzz__huoji", "wzzz__kanpo", "bazhen" }
Fk:loadTranslationTable{
  ["wzzz__wolong"] = "卧龙诸葛亮",
  ["#wzzz__wolong"] = "卧龙",
  ["illustrator:wzzz__wolong"] = "第七个桔子",
}

General:new(extension, "wzzz__hujinding", "shu", 2, 5, General.Female):addSkills { "wzzz__renshi", "wzzz__wuyuan", "huaizi" }
Fk:loadTranslationTable{
  ["wzzz__hujinding"] = "胡金定",
  ["#wzzz__hujinding"] = "怀子求怜",
  ["illustrator:wzzz__hujinding"] = "花狐貂",

  ["~wzzz__hujinding"] = "从小到大，最不乖的就是你。",
}

General:new(extension, "wzzz__huanghao", "shu", 3):addSkills { "wzzz__qinqing", "huisheng", "cunwei" }
Fk:loadTranslationTable{
  ["wzzz__huanghao"] = "黄皓",
  ["#wzzz__huanghao"] = "便辟佞慧",
  ["illustrator:wzzz__huanghao"] = "zoo",

  ["~wzzz__huanghao"] = "",
}

General:new(extension, "wzzz__guanyu", "shu", 4):addSkills { "wzzz__huwei", "ex__wusheng", "wzzz__qinglong", "ex__yijue" }
Fk:loadTranslationTable{
  ["wzzz__guanyu"] = "关羽",
  ["#wzzz__guanyu"] = "美髯公",
  ["illustrator:wzzz__guanyu"] = "魔奇士",

  ["$ex__wusheng_wzzz__guanyu1"] = "又一个刀下亡魂！",
  ["$ex__wusheng_wzzz__guanyu2"] = "忠义当先，有进无退！",
  ["$ex__yijue_wzzz__guanyu1"] = "将军之恩，今日两清！",
  ["$ex__yijue_wzzz__guanyu2"] = "日后再见，休怪关某不留情面！",
  ["~wzzz__guanyu"] = "桃园一拜，此生不改！",
}

General:new(extension, "wzzz__xiahoushi", "shu", 3, 3, General.Female):addSkills { "qiaoshi", "ty_ex__yanyu" }
Fk:loadTranslationTable{
  ["wzzz__xiahoushi"] = "夏侯氏",
  ["#wzzz__xiahoushi"] = "探缘撷睦",
  ["illustrator:wzzz__xiahoushi"] = "凡果",

  ["$qiaoshi_wzzz__xiahoushi1"] = "拾樵城郭边，似有苔花开。",
  ["$qiaoshi_wzzz__xiahoushi2"] = "拾樵采薇，怡然自足。",
  ["$ty_ex__yanyu_wzzz__xiahoushi1"] = "燕语呢喃唤君归！",
  ["$ty_ex__yanyu_wzzz__xiahoushi2"] = "燕燕于飞，差池其羽。",
  ["~wzzz__xiahoushi"] = "玄鸟不曾归，君亦不再来……",
}

General:new(extension, "wzzz__xiahouba", "shu", 4):addSkills { "wzzz__baobian", "wzzz__baolie" }
Fk:loadTranslationTable{
  ["wzzz__xiahouba"] = "夏侯霸",
  ["#wzzz__xiahouba"] = "棘途壮志",
  ["illustrator:wzzz__xiahouba"] = "秋呆呆",

  ["$ol_ex__tiaoxin_wzzz__xiahouba1"] = "尔等，也配与本将军对阵！",
  ["$ol_ex__tiaoxin_wzzz__xiahouba2"] = "取你头颅，亦如探囊取物！",
  ["$ex__paoxiao_wzzz__xiahouba1"] = "今日可大开杀戒！",
  ["$ex__paoxiao_wzzz__xiahouba2"] = "将士们，冲！",
  ["$ol_ex__shensu_wzzz__xiahouba1"] = "轻骑突袭，制胜决于速度！",
  ["$ol_ex__shensu_wzzz__xiahouba2"] = "速战，速退！",
  ["~wzzz__xiahouba"] = "终是逃不过这一劫……",
}

General:new(extension, "wzzz__wuyi", "shu", 4):addSkills { "wzzz__benxi" }
Fk:loadTranslationTable{
  ["wzzz__wuyi"] = "吴懿",
  ["#wzzz__wuyi"] = "建兴鞍辔",
  ["illustrator:wzzz__wuyi"] = "错落宇宙",

  ["~wzzz__wuyi"] = "道阻且长，行将不至……",
}

General:new(extension, "wzzz__mizhu", "shu", 3):addSkills { "jugu", "wzzz__ziyuan" }
Fk:loadTranslationTable{
  ["wzzz__mizhu"] = "糜竺",
  ["#wzzz__mizhu"] = "挥金追义",
  ["illustrator:wzzz__mizhu"] = "Thinking",

  ["$jugu_wzzz__mizhu1"] = "有钱就是这么任性。",
  ["$jugu_wzzz__mizhu2"] = "钱只是手段，从来都不是目的。",
  ["~wzzz__mizhu"] = "钱财，散尽……",
}

General:new(extension, "wzzz__zhurong", "shu", 4, 4, General.Female):addSkills { "juxiang", "os_ex__lieren", "wzzz__changbiao" }
Fk:loadTranslationTable{
  ["wzzz__zhurong"] = "祝融",
  ["#wzzz__zhurong"] = "野性的女王",
  ["illustrator:wzzz__zhurong"] = "MUMU",

  ["$juxiang_wzzz__zhurong1"] = "祝融氏子民，可御百兽！",
  ["$juxiang_wzzz__zhurong2"] = "未战先怯？此汉人战法乎？哈哈哈哈！",
  ["$os_ex__lieren_wzzz__zhurong1"] = "此刀既出，必饮敌血而归！",
  ["$os_ex__lieren_wzzz__zhurong2"] = "妾有飞刀五口，百发百中！",
  ["~wzzz__zhurong"] = "大王慢行，妾身来了……",
}

General:new(extension, "wzzz__huangyueying", "shu", 3, 3, General.Female):addSkills { "wzzz__jizhi", "ex__qicai", "wzzz__jiqiao" }
Fk:loadTranslationTable{
  ["wzzz__huangyueying"] = "黄月英",
  ["#wzzz__huangyueying"] = "归隐的杰女",
  ["illustrator:wzzz__huangyueying"] = "秋呆呆",

  ["~wzzz__huangyueying"] = "吾儿须记，忠孝之道。",
}

General:new(extension, "wzzz__masu", "shu", 3):addSkills { "ol__sanyao", "ty_ex__zhiman", "huilei" }
Fk:loadTranslationTable{
  ["wzzz__masu"] = "马谡",
  ["#wzzz__masu"] = "军略之才器",
  ["illustrator:wzzz__masu"] = "张帅",

  ["$ol__sanyao_wzzz__masu1"] = "胸有成竹，料敌机先。",
  ["$ol__sanyao_wzzz__masu2"] = "看我略施小计。",
  ["$ty_ex__zhiman_wzzz__masu1"] = "欲敌兵，负其心，此乃上计。",
  ["$ty_ex__zhiman_wzzz__masu2"] = "幼常愿为丞相谋。",
  ["~wzzz__masu"] = "因才而起，为才所害啊。",
}

General:new(extension, "wzzz__guanxingzhangbao", "shu", 4):addSkills { "wzzz__fuhun", "wzzz__tongxin" }
Fk:loadTranslationTable{
  ["wzzz__guanxingzhangbao"] = "关兴张苞",
  ["#wzzz__guanxingzhangbao"] = "将门虎子",
  ["illustrator:wzzz__guanxingzhangbao"] = "biou09",

  ["$ex__wusheng_wzzz__guanxingzhangbao"] = "蜀汉重任，后继有人！",
  ["~wzzz__guanxingzhangbao"] = "不得父亲之遗志，未习父亲之神",
}

General:new(extension, "wzzz__pangtong", "shu", 3):addSkills { "ol_ex__lianhuan", "wzzz__niepan" }
Fk:loadTranslationTable{
  ["wzzz__pangtong"] = "庞统",
  ["#wzzz__pangtong"] = "凤雏",
  ["illustrator:wzzz__pangtong"] = "凝聚永恒",

  ["$ol_ex__lianhuan_wzzz__pangtong1"] = "一计累敌，一计攻敌。",
  ["$ol_ex__lianhuan_wzzz__pangtong2"] = "用计者，非一计之可孤行，必有数计以襄之也。",
  ["$ol_ex__kanpo_wzzz__pangtong1"] = "卧龙之才，吾也略懂。",
  ["$ol_ex__kanpo_wzzz__pangtong2"] = "这些小伎俩，逃不出我的眼睛。",
  ["~wzzz__pangtong"] = "落……凤……坡……",
}

General:new(extension, "wzzz__maliang", "shu", 3):addSkills { "wzzz__zishu", "wzzz__yingyuan", "wzzz__xiemu" }
Fk:loadTranslationTable{
  ["wzzz__maliang"] = "马良",
  ["#wzzz__maliang"] = "白眉智士",
  ["illustrator:wzzz__maliang"] = "王立雄",

  ["~wzzz__maliang"] = "这样还是失败了吗……",
}

General:new(extension, "wzzz__zhangfei", "shu", 4):addSkills { "wzzz__paoxiao", "wzzz__tishen" }
Fk:loadTranslationTable{
  ["wzzz__zhangfei"] = "张飞",
  ["#wzzz__zhangfei"] = "万夫不当",
  ["illustrator:wzzz__zhangfei"] = "鬼画府",

  ["~wzzz__zhangfei"] = "悔不听大哥教导。",
}

General:new(extension, "wzzz__dongyun", "shu", 3):addSkills { "wzzz__sheyan", "bingzheng" }
Fk:loadTranslationTable{
  ["wzzz__dongyun"] = "董允",
  ["#wzzz__dongyun"] = "骨鲠良相",
  ["illustrator:wzzz__dongyun"] = "玖等仁品",

  ["~wzzz__dongyun"] = "大汉，要亡于宦官之手了……",
}

General:new(extension, "wzzz__weiyan", "shu", 4):addSkills { "wzzz__kuanggu", "m_ex__qimou" }
Fk:loadTranslationTable{
  ["wzzz__weiyan"] = "魏延",
  ["#wzzz__weiyan"] = "嗜血的独狼",
  ["illustrator:wzzz__weiyan"] = "酸包",

  ["$m_ex__qimou_wzzz__weiyan1"] = "丞相用吾之谋，定可一举大胜！",
  ["$m_ex__qimou_wzzz__weiyan2"] = "今假延精兵五千，十日之内必下长安！",
  ["~wzzz__weiyan"] = "丞相怯于用险，只恨己才用之不尽……",
}

General:new(extension, "wzzz__liuchen", "shu", 4):addSkills { "wzzz__zhanjue", "wzzz__qinwang" }
Fk:loadTranslationTable{
  ["wzzz__liuchen"] = "刘谌",
  ["#wzzz__liuchen"] = "血荐轩辕",
  ["illustrator:wzzz__liuchen"] = "琛·美弟奇",

  ["~wzzz__liuchen"] = "无言对百姓，有愧见先祖……",
}

General:new(extension, "wzzz__huangquan", "shu", 3):addSkills { "wzzz__choujin", "wzzz__jianji", "wzzz__tujue" }
Fk:loadTranslationTable{
  ["wzzz__huangquan"] = "黄权",
  ["#wzzz__huangquan"] = "道绝殊途",
  ["illustrator:wzzz__huangquan"] = "君桓文化",

  ["~wzzz__huangquan"] = "大江阻断，归乡路。",
}

--步练师√ 手杀留赞× 大乔√ 岑昏√ 孙皓× 张昭张纮√ 丁奉√ 韩当√ 凌统√ 诸葛瑾√
--孙尚香√ OL诸葛恪× 朱桓√ 鲁肃√ 手杀蒋钦× 陆逊√ 步骘√ 甘宁√ 凌操√ 孙权×
--孙茹√ 周鲂√ OL界太史慈× 周泰√ 潘濬× 虞翻√ 新服孙鲁育× OL界小乔× 顾雍√ 朱然√
--孙登√ 全琮√ 祖茂√ 唐咨× 周瑜√ 孙坚× 孙策× 吕蒙√ 黄盖× 徐盛√ SP庞统√ 文鸯√

General:new(extension, "wzzz__bulianshi", "wu", 3, 3, General.Female):addSkills { "wzzz__anxu", "zhuiyi" }
Fk:loadTranslationTable{
  ["wzzz__bulianshi"] = "步练师",
  ["#wzzz__bulianshi"] = "无冕之后",
  ["illustrator:wzzz__bulianshi"] = "anber&罔両",

  ["$zhuiyi_wzzz__bulianshi1"] = "忆昔君王恩，恩情自难忘。",
  ["$zhuiyi_wzzz__bulianshi2"] = "难续今世缘，泪满长相忆。",
  ["~wzzz__bulianshi"] = "陛下盛宠，妾身来世再还……",
}

General:new(extension, "wzzz__daqiao", "wu", 3, 3, General.Female):addSkills { "ex__guose", "liuli", "wzzz__wanrong" }
Fk:loadTranslationTable{
  ["wzzz__daqiao"] = "大乔",
  ["#wzzz__daqiao"] = "矜持之花",
  ["illustrator:wzzz__daqiao"] = "鬼画府",

  ["~wzzz__daqiao"] = "此心无可依，惟有泣别离……",
}

General:new(extension, "wzzz__cenhun", "wu", 4):addSkills { "jishe", "lianhuo", "wzzz__wudu" }
Fk:loadTranslationTable{
  ["wzzz__cenhun"] = "岑昏",
  ["#wzzz__cenhun"] = "伐梁倾瓴",
  ["illustrator:wzzz__cenhun"] = "绘聚一堂",

  ["$jishe_wzzz__cenhun1"] = "国富民强，哪个敢进犯？",
  ["$jishe_wzzz__cenhun2"] = "哈哈哈哈，要的就是今朝得益。",
  ["$lianhuo_wzzz__cenhun1"] = "为、为什么！",
  ["$lianhuo_wzzz__cenhun2"] = "你们当初也都是同意的！",
  ["~wzzz__cenhun"] = "杀了我，又于事何补……",
}

General:new(extension, "wzzz__zhangzhaozhanghong", "wu", 3):addSkills { "wzzz__zhijian", "guzheng" }
Fk:loadTranslationTable{
  ["wzzz__zhangzhaozhanghong"] = "张昭张纮",
  ["#wzzz__zhangzhaozhanghong"] = "经天纬地",
  ["illustrator:wzzz__zhangzhaozhanghong"] = "九二爻辞",

  ["$guzheng_wzzz__zhangzhaozhanghong1"] = "固邦安政，以稳吴国基业。",
  ["$guzheng_wzzz__zhangzhaozhanghong2"] = "稳固内政，方能兴于乱世。",
  ["~wzzz__zhangzhaozhanghong"] = "唉……老了……老了……",
}

General:new(extension, "wzzz__dingfeng", "wu", 4):addSkills { "ol__duanbing", "wzzz__fenxun" }
Fk:loadTranslationTable{
  ["wzzz__dingfeng"] = "丁奉",
  ["#wzzz__dingfeng"] = "清侧重臣",
  ["illustrator:wzzz__dingfeng"] = "魔鬼鱼",

  ["$ol__duanbing_wzzz__dingfeng1"] = "众将官，短刀出鞘。",
  ["$ol__duanbing_wzzz__dingfeng2"] = "短兵轻甲，也可取汝性命！",
  ["~wzzz__dingfeng"] = "这风，太冷了。",
}

General:new(extension, "wzzz__handang", "wu", 4):addSkills { "wzzz__gongqi", "ty_ex__jiefan" }
Fk:loadTranslationTable{
  ["wzzz__handang"] = "韩当",
  ["#wzzz__handang"] = "石城侯",
  ["illustrator:wzzz__handang"] = "XXX",

  ["$ty_ex__jiefan_wzzz__handang1"] = "公且放心，这里有我。",
  ["$ty_ex__jiefan_wzzz__handang2"] = "排愁消烦忧，祛害避凶邪。",
  ["~wzzz__handang"] = "臣将战死，难为君王解忧了。",
}

General:new(extension, "wzzz__lingtong", "wu", 4):addSkills { "xuanfeng", "ty_ex__yongjin" }
Fk:loadTranslationTable{
  ["wzzz__lingtong"] = "凌统",
  ["#wzzz__lingtong"] = "豪情烈胆",
  ["illustrator:wzzz__lingtong"] = "第七个桔子",

  ["$xuanfeng_wzzz__lingtong1"] = "短兵相接，教尔等片甲不留！",
  ["$xuanfeng_wzzz__lingtong2"] = "急军先行，斩将，夺城，再败军。",
  ["$ty_ex__yongjin_wzzz__lingtong1"] = "虎贵奋勇，城虽坚亦可一鼓而下！",
  ["$ty_ex__yongjin_wzzz__lingtong2"] = "一鼓奋勇，二鼓进击，三鼓破敌！",
  ["~wzzz__lingtong"] = "公绩之犬子就托于主公了。",
}

General:new(extension, "wzzz__zhugejin", "wu", 3):addSkills { "huanshi", "wzzz__hongyuan", "wzzz__mingzhe" }
Fk:loadTranslationTable{
  ["wzzz__zhugejin"] = "诸葛瑾",
  ["#wzzz__zhugejin"] = "联盟的维系者",
  ["illustrator:wzzz__zhugejin"] = "LiuHeng",

  ["~wzzz__zhugejin"] = "君臣不相负，来世复君臣。",
}

General:new(extension, "wzzz__sunshangxiang", "wu", 3, 3, General.Female):addSkills { "wzzz__yuanding", "ex__jieyin", "wzzz__liangzhu", "xiaoji" }
Fk:loadTranslationTable{
  ["wzzz__sunshangxiang"] = "孙尚香",
  ["#wzzz__sunshangxiang"] = "弓腰姬",
  ["illustrator:wzzz__sunshangxiang"] = "暗金",

  ["$ex__jieyin_wzzz__sunshangxiang1"] = "君若不负吾心，妾自随君千里。",
  ["$ex__jieyin_wzzz__sunshangxiang2"] = "夫妻之情既断，何必再问归期！",
  ["$xiaoji_wzzz__sunshangxiang1"] = "吾之所通，何止十八般兵刃！",
  ["$xiaoji_wzzz__sunshangxiang2"] = "既如此，就让尔等见识一番！",
  ["~wzzz__sunshangxiang"] = "此去一别，竟无再见之日……",
}

General:new(extension, "wzzz__zhuhuan", "wu", 4):addSkills { "wzzz__fenli", "wzzz__pingkou" }
Fk:loadTranslationTable{
  ["wzzz__zhuhuan"] = "朱桓",
  ["#wzzz__zhuhuan"] = "中洲拒天人",
  ["illustrator:wzzz__zhuhuan"] = "NOVART",

  ["~wzzz__zhuhuan"] = "我不要死在这病榻之上……",
}

General:new(extension, "wzzz__lusu", "wu", 3):addSkills { "haoshi", "ol_ex__dimeng" }
Fk:loadTranslationTable{
  ["wzzz__lusu"] = "鲁肃",
  ["#wzzz__lusu"] = "独断的外交家",
  ["illustrator:wzzz__lusu"] = "YanBai",

  ["$haoshi_wzzz__lusu1"] = "拿好了，都是你的。",
  ["$haoshi_wzzz__lusu2"] = "愿尽此才，普济天下苍生。",
  ["$ol_ex__dimeng_wzzz__lusu1"] = "请各位，都给在下一个面子。",
  ["$ol_ex__dimeng_wzzz__lusu2"] = "敌人的敌人，都是朋友。",
  ["~wzzz__lusu"] = "一生任劳任怨，我亦不悔。",
}

General:new(extension, "wzzz__luxun", "wu", 3):addSkills{ "ex__qianxun", "ex__lianying", "wzzz__shunshi" }
Fk:loadTranslationTable{
  ["wzzz__luxun"] = "陆逊",
  ["#wzzz__luxun"] = "儒生雄才",
	["illustrator:wzzz__luxun"] = "木美人",

  ["$ex__qianxun_wzzz__luxun1"] = "敦兮其若朴，旷兮其若谷。",
  ["$ex__qianxun_wzzz__luxun2"] = "屈诸君使相承望者，能忍辱负重故也。",
  ["$ex__lianying_wzzz__luxun1"] = "熊熊烈火，连绵不绝。",
  ["$ex__lianying_wzzz__luxun2"] = "无中方能生有。",
  ["~wzzz__luxun"] = "废嫡立庶，有违祖制……",
}

General:new(extension, "wzzz__buzhi", "wu", 3):addSkills { "hongde", "wzzz__dingpan" }
Fk:loadTranslationTable{
  ["wzzz__buzhi"] = "步骘",
  ["#wzzz__buzhi"] = "积跬靖边",
  ["illustrator:wzzz__buzhi"] = "张帅",

  ["$hongde_wzzz__buzhi1"] = "唯厚德者，能受多福。",
  ["$hongde_wzzz__buzhi2"] = "将军厚德，受之无愧。",
  ["~wzzz__buzhi"] = "百无一用……是书生……",
}

General:new(extension, "wzzz__ganning", "wu", 4):addSkills { "wzzz__qixi", "wzzz__fenwei" }
Fk:loadTranslationTable{
  ["wzzz__ganning"] = "甘宁",
  ["#wzzz__ganning"] = "锦帆游侠",
  ["illustrator:wzzz__ganning"] = "第七个桔子",

  ["~wzzz__ganning"] = "彝陵，看你们的了……",
}

General:new(extension, "wzzz__lingcao", "wu", 4, 5):addSkills { "dujin", "wzzz__dufeng" }
Fk:loadTranslationTable{
  ["wzzz__lingcao"] = "凌操",
  ["#wzzz__lingcao"] = "激流勇进",
  ["illustrator:wzzz__lingcao"] = "黯荧岛",

  ["~wzzz__lingcao"] = "甘宁小儿，为何暗箭伤人！",
}

General:new(extension, "wzzz__sunru", "wu", 3, 3, General.Female):addSkills { "yingjian", "wzzz__shixin" }
Fk:loadTranslationTable{
  ["wzzz__sunru"] = "孙茹",
  ["#wzzz__sunru"] = "呦呦鹿鸣",
  ["illustrator:wzzz__sunru"] = "石蝉",

  ["~wzzz__sunru"] = "伯言，抗儿便托付于你了……",
}

General:new(extension, "wzzz__zhoufang", "wu", 3):addSkills { "duanfa", "wzzz__youdi" }
Fk:loadTranslationTable{
  ["wzzz__zhoufang"] = "周鲂",
  ["#wzzz__zhoufang"] = "下发载义",
  ["illustrator:wzzz__zhoufang"] = "zoo",

  ["~wzzz__zhoufang"] = "",
}

General:new(extension, "wzzz__zhoutai", "wu", 4):addSkills { "ol__buqu", "wzzz__fenji" }
Fk:loadTranslationTable{
  ["wzzz__zhoutai"] = "周泰",
  ["#wzzz__zhoutai"] = "历战之躯",
  ["illustrator:wzzz__zhoutai"] = "魔奇士",

  ["$ol__buqu_wzzz__zhoutai1"] = "力战之躯，岂能倒下。",
  ["$ol__buqu_wzzz__zhoutai2"] = "休想过我这关。",
  ["~wzzz__zhoutai"] = "这点，小伤……",
}

General:new(extension, "wzzz__yufan", "wu", 3):addSkills { "wzzz__zongxuan", "wzzz__zhiyan" }
Fk:loadTranslationTable{
  ["wzzz__yufan"] = "虞翻",
  ["#wzzz__yufan"] = "狂直之士",
  ["illustrator:wzzz__yufan"] = "YanBai",

  ["~wzzz__yufan"] = "彼皆死人，何语神仙？",
}

General:new(extension, "wzzz__guyong", "wu", 3):addSkills { "ty_ex__shenxing", "wzzz__bingyi" }
Fk:loadTranslationTable{
  ["wzzz__guyong"] = "顾雍",
  ["#wzzz__guyong"] = "庙堂的玉磐",
  ["illustrator:wzzz__guyong"] = "张帅",

  ["$ty_ex__shenxing_wzzz__guyong1"] = "不言则已，言出，必中。",
  ["$ty_ex__shenxing_wzzz__guyong2"] = "言必信，行必果！",
  ["~wzzz__guyong"] = "初心不改，方得始终！",
}

General:new(extension, "wzzz__zhuran", "wu", 4):addSkills { "wzzz__danshou" }
Fk:loadTranslationTable{
  ["wzzz__zhuran"] = "朱然",
  ["#wzzz__zhuran"] = "不动之督",
  ["illustrator:wzzz__zhuran"] = "凡果",

  ["~wzzz__zhuran"] = "赤胆已酬，足奉慈亲。",
}

General:new(extension, "wzzz__sundeng", "wu", 4):addSkills { "wzzz__kuangbi" }
Fk:loadTranslationTable{
  ["wzzz__sundeng"] = "孙登",
  ["#wzzz__sundeng"] = "才高德茂",
  ["illustrator:wzzz__sundeng"] = "凝聚永恒",

  ["~wzzz__sundeng"] = "登，愿在天护佑，吴之昌盛。",
}

General:new(extension, "wzzz__quancong", "wu", 4):addSkills { "wzzz__yaoming" }
Fk:loadTranslationTable{
  ["wzzz__quancong"] = "全琮",
  ["#wzzz__quancong"] = "慕势耀族",
  ["illustrator:wzzz__quancong"] = "漫想族",

  ["~wzzz__quancong"] = "吾逐名如筑室道谋，而是用终不溃于成。",
}

General:new(extension, "wzzz__zumao", "wu", 4):addSkills { "wzzz__yinbing", "juedi" }
Fk:loadTranslationTable{
  ["wzzz__zumao"] = "祖茂",
  ["#wzzz__zumao"] = "碧血染赤帻",
  ["illustrator:wzzz__zumao"] = "王忠维",

  ["$juedi_wzzz__zumao1"] = "我们都别想活着离开！",
  ["$juedi_wzzz__zumao2"] = "胜利，或者死！",
  ["~wzzz__zumao"] = "这一次，是走不脱了……",
}

General:new(extension, "wzzz__zhouyu", "wu", 3):addSkills { "wzzz__yingzi", "wzzz__fanjian" }
Fk:loadTranslationTable{
  ["wzzz__zhouyu"] = "周瑜",
  ["#wzzz__zhouyu"] = "大都督",
  ["illustrator:wzzz__zhouyu"] = "biou09",

  ["~wzzz__zhouyu"] = "天下已三分，我的使命也结束了……",
}

General:new(extension, "wzzz__lvmeng", "wu", 4):addSkills { "keji", "ol_ex__qinxue", "wzzz__botu" }
Fk:loadTranslationTable{
  ["wzzz__lvmeng"] = "吕蒙",
  ["#wzzz__lvmeng"] = "士别三日",
  ["illustrator:wzzz__lvmeng"] = "小牛",

  ["$keji_wzzz__lvmeng1"] = "韬光养晦，谋定而动。",
  ["$keji_wzzz__lvmeng2"] = "韬光以晦计，佯病以懈敌。",
  ["$ol_ex__qinxue_wzzz__lvmeng1"] = "武夫苦读则明智，茅塞顿开。",
  ["$ol_ex__qinxue_wzzz__lvmeng2"] = "兵书之玄妙，妙不可言呐。",
  ["$gongxin_wzzz__lvmeng1"] = "攻心破敌，智取三郡。",
  ["$gongxin_wzzz__lvmeng2"] = "知其弱，方能攻其心。",
  ["~wzzz__lvmeng"] = "病体残躯，无力回天。",
}

General:new(extension, "wzzz__xusheng", "wu", 4):addSkills { "m_ex__pojun", "wzzz__yicheng" }
Fk:loadTranslationTable{
  ["wzzz__xusheng"] = "徐盛",
  ["#wzzz__xusheng"] = "江东的铁壁",
  ["illustrator:wzzz__xusheng"] = "铁杵文化",

  ["~wzzz__xusheng"] = "盛只恨，不能再为主公，破敌致胜了。",
}

General:new(extension, "wzzz2__pangtong", "wu", 3):addSkills { "wzzz__guolun", "zhanji", "wzzz__songsang" }
Fk:loadTranslationTable{
  ["wzzz2__pangtong"] = "庞统",
  ["#wzzz2__pangtong"] = "南州士冠",
  ["illustrator:wzzz2__pangtong"] = "梦回唐朝",

  ["$zhanji_wzzz2__pangtong1"] = "吾非百里才，必有千里之行。",
  ["$zhanji_wzzz2__pangtong2"] = "展吾骥足，施吾羽翅。",
  ["~wzzz2__pangtong"] = "雏凤未飞已先陨。",
}

General:new(extension, "wzzz__wenyang", "wu", 4):addSkills { "quedi", "mobile__choujue", "wzzz__chongjian" }
Fk:loadTranslationTable{
  ["wzzz__wenyang"] = "文鸯",
  ["#wzzz__wenyang"] = "独骑破军",
  ["illustrator:wzzz__wenyang"] = "鬼画府",

  ["~wzzz__wenyang"] = "半生功业，而见疑于一家之言，岂能无怨！",
}

--新服界陈宫× SP赵云√ 沮授√ SP孙策× SP吕布√ 贾诩√ 貂蝉√ SP马超√ 马腾× 刘协×
--伏完√ 手杀高览× 麴义√ 庞德公√ 新服潘凤× 李儒√ 华雄√ 新服界高顺× 张郃√ 新服界公孙渊×
--孟获√ 公孙瓒√ 韩遂√ 蔡文姬√ 于禁√ 刘焉√ 何进√ 华佗√ 张角× 董卓×
--吕布√ 张鲁√ 丁原× 许攸√ OL界蔡夫人× 郭图逄纪√ 颜良文丑√ 新服刘琦× 袁绍× 李傕√ 刘协× 袁术√ 左慈 杜预√

General:new(extension, "wzzz__zhaoyun", "qun", 3):addSkills { "ol_ex__longdan", "chongzhen", "wzzz__jiuzhu" }
Fk:loadTranslationTable{
  ["wzzz__zhaoyun"] = "赵云",
  ["#wzzz__zhaoyun"] = "常山的游龙",
  ["illustrator:wzzz__zhaoyun"] = "云涯",

  ["$ol_ex__longdan_wzzz__zhaoyun1"] = "浑身是胆，子龙是也！",
  ["$ol_ex__longdan_wzzz__zhaoyun2"] = "血气刚强，勇胆猛戾！",
  ["$chongzhen_wzzz__zhaoyun1"] = "冲阵斩级，自依恒赏！",
  ["$chongzhen_wzzz__zhaoyun2"] = "敢随我冲阵者，赏！",
  ["~wzzz__zhaoyun"] = "涯角摧折！",
}

General:new(extension, "wzzz__jvshou", "qun", 3):addSkills { "mini__jianying", "ty_ex__shibei" }
Fk:loadTranslationTable{
  ["wzzz__jvshou"] = "沮授",
  ["#wzzz__jvshou"] = "监军谋国",
  ["illustrator:wzzz__jvshou"] = "琛·美弟奇",

  ["$mini__jianying_wzzz__jvshou1"] = "进军屯守，徐攻渐取。",
  ["$mini__jianying_wzzz__jvshou2"] = "扎营渐进，蚕食河南！",
  ["$ty_ex__shibei_wzzz__jvshou1"] = "宁死不降，休要多言。",
  ["$ty_ex__shibei_wzzz__jvshou2"] = "身虽辱，志不屈！",
  ["~wzzz__jvshou"] = "魂归袁氏，死不叛离！",
}

General:new(extension, "wzzz__lvbu", "qun", 4):addSkills { "wzzz__zhanshen" }
Fk:loadTranslationTable{
  ["wzzz__lvbu"] = "吕布",
  ["#wzzz__lvbu"] = "武的化身",
  ["illustrator:wzzz__lvbu"] = "第七个桔子",

  ["~wzzz__lvbu"] = "不可能！",
}

General:new(extension, "wzzz__jiaxu", "qun", 3):addSkills { "wzzz__wansha", "ol_ex__luanwu", "wzzz__weimu" }
Fk:loadTranslationTable{
  ["wzzz__jiaxu"] = "贾诩",
  ["#wzzz__jiaxu"] = "冷酷的毒士",
  ["illustrator:wzzz__jiaxu"] = "凝聚永恒",

  ["~wzzz__jiaxu"] = "此劫，我亦有所算……",
}

General:new(extension, "wzzz__diaochan", "qun", 3, 3, General.Female):addSkills { "wzzz__qingshic", "lijian", "lihun", "wzzz__biyue" }
Fk:loadTranslationTable{
  ["wzzz__diaochan"] = "貂蝉",
  ["#wzzz__diaochan"] = "绝世的舞姬",
  ["illustrator:wzzz__diaochan"] = "LiuHeng",

  ["~wzzz__diaochan"] = "父亲大人，对不起……",
}

General:new(extension, "wzzz2__machao", "qun", 4):addSkills { "wzzz__zhuiji", "ol__shichou" }
Fk:loadTranslationTable{
  ["wzzz2__machao"] = "马超",
  ["#wzzz2__machao"] = "西凉的猛狮",
  ["illustrator:wzzz2__machao"] = "凝聚永恒",

  ["~wzzz2__machao"] = "父亲！父亲！！",
}

General:new(extension, "wzzz__fuwan", "qun", 4):addSkills { "wzzz__moukui" }
Fk:loadTranslationTable{
  ["wzzz__fuwan"] = "伏完",
  ["#wzzz__fuwan"] = "沉毅的国丈",
  ["illustrator:wzzz__fuwan"] = "biou09",

  ["~wzzz__fuwan"] = "乱世之中何以自保……",
}

General:new(extension, "wzzz__quyi", "qun", 4):addSkills { "wzzz__fuji", "wzzz__jiaozi" }
Fk:loadTranslationTable{
  ["wzzz__quyi"] = "麴义",
  ["#wzzz__quyi"] = "名门的骁将",
  ["illustrator:wzzz__quyi"] = "秋呆呆",

  ["~wzzz__quyi"] = "我为主公戎马一生，主公为何如此对我……",
}

General:new(extension, "wzzz__pangdegong", "qun", 3):addSkills { "wzzz__yinship", "wzzz__pingcai" }
Fk:loadTranslationTable{
  ["wzzz__pangdegong"] = "庞德公",
  ["#wzzz__pangdegong"] = "德懿举世",
  ["illustrator:wzzz__pangdegong"] = "Town",

  ["~wzzz__pangdegong"] = "吾知人而不自知，何等荒唐。",
}

General:new(extension, "wzzz__liru", "qun", 3):addSkills { "juece", "wzzz__mieji", "fencheng" }
Fk:loadTranslationTable{
  ["wzzz__liru"] = "李儒",
  ["#wzzz__liru"] = "魔仕",
  ["illustrator:wzzz__liru"] = "zoo",

  ["$juece_wzzz__liru1"] = "我，最喜欢落井下石。",
  ["$juece_wzzz__liru2"] = "一无所有？那就拿命来填！",
  ["$fencheng_wzzz__liru1"] = "我要这满城的人都来给你陪葬。",
  ["$fencheng_wzzz__liru2"] = "一把火烧他个精光吧！诶啊哈哈哈哈哈~",
  ["~wzzz__liru"] = "乱世的好戏才刚刚开始……",
}

General:new(extension, "wzzz__huaxiong", "qun", 6):addSkills { "wzzz__yaowu", "wzzz__shizhan" }
Fk:loadTranslationTable{
  ["wzzz__huaxiong"] = "华雄",
  ["#wzzz__huaxiong"] = "魔将",
  ["illustrator:wzzz__huaxiong"] = "spike",

  ["~wzzz__huaxiong"] = "原来你是故意示弱。",
}

General:new(extension, "wzzz__zhanghe", "qun", 4):addSkills { "wzzz__qiaobian" }
Fk:loadTranslationTable{
  ["wzzz__zhanghe"] = "张郃",
  ["#wzzz__zhanghe"] = "料敌机先",
  ["illustrator:wzzz__zhanghe"] = "地狱许",

  ["~wzzz__zhanghe"] = "舍身为国，虽死无憾……",
}

General:new(extension, "wzzz__menghuo", "qun", 4):addSkills { "wzzz__huoshou", "wzzz__zaiqi" }
Fk:loadTranslationTable{
  ["wzzz__menghuo"] = "孟获",
  ["#wzzz__menghuo"] = "南蛮王",
  ["illustrator:wzzz__menghuo"] = "凡果",

  ["~wzzz__menghuo"] = "有材而得生，无材而得纵……",
}

General:new(extension, "wzzz__gongsunzan", "qun", 4):addSkills { "ty_ex__yicong", "wzzz__qiaomeng" }
Fk:loadTranslationTable{
  ["wzzz__gongsunzan"] = "公孙瓒",
  ["#wzzz__gongsunzan"] = "白马将军",
  ["illustrator:wzzz__gongsunzan"] = "君桓文化",

  ["$ty_ex__yicong_wzzz__gongsunzan1"] = "苍天可鉴，白马为誓！",
  ["$ty_ex__yicong_wzzz__gongsunzan2"] = "义之所至，生死相随！",
  ["~wzzz__gongsunzan"] = "秋风卷枯草，再无白马踪。",
}

General:new(extension, "wzzz__hansui", "qun", 4):addSkills { "ty__niluan", "weiwu", "wzzz__xiaoxi" }
Fk:loadTranslationTable{
  ["wzzz__hansui"] = "韩遂",
  ["#wzzz__hansui"] = "雄踞北疆",
  ["illustrator:wzzz__hansui"] = "盲特",

  ["~wzzz__hansui"] = "称雄三十载，一败化为尘……",
}

General:new(extension, "wzzz__caiwenji", "qun", 3, 3, General.Female):addSkills { "wzzz__beijia", "wzzz__mozhi", "chenqing", "duanchang" }
Fk:loadTranslationTable{
  ["wzzz__caiwenji"] = "蔡文姬",
  ["#wzzz__caiwenji"] = "金璧之才",
  ["illustrator:wzzz__caiwenji"] = "town",

  ["$chenqing_wzzz__caiwenji1"] = "虎士成林，何惜疾足一骑。",
  ["$chenqing_wzzz__caiwenji2"] = "翩翩吹我衣，肃肃入我耳。",
  ["~wzzz__caiwenji"] = "今生悲苦，总算完结了。",
}

General:new(extension, "wzzz__yujin", "qun", 4):addSkills { "wzzz__yizhong", "wzzz__zhenjun" }
Fk:loadTranslationTable{
  ["wzzz__yujin"] = "于禁",
  ["#wzzz__yujin"] = "讨暴坚垒",
  ["illustrator:wzzz__yujin"] = "小北风巧绘",

  ["~wzzz__yujin"] = "洪水滔天，大势已去……",
}

General:new(extension, "wzzz__liuyan", "qun", 3):addSkills { "wzzz__tushe", "limu" }
Fk:loadTranslationTable{
  ["wzzz__liuyan"] = "刘焉",
  ["#wzzz__liuyan"] = "裂土之宗",
  ["illustrator:wzzz__liuyan"] = "心中一凛",

  ["$limu_wzzz__liuyan1"] = "米贼作乱，吾必为益州自保。",
  ["$limu_wzzz__liuyan2"] = "废史立牧，可得一方安定。",
  ["~wzzz__liuyan"] = "背疮难治，世子难继。",
}

General:new(extension, "wzzz__hejin", "qun", 4):addSkills { "ty__mouzhu", "wzzz__yanhuo" }
Fk:loadTranslationTable{
  ["wzzz__hejin"] = "何进",
  ["#wzzz__hejin"] = "色厉内荏",
  ["illustrator:wzzz__hejin"] = "凡果_棉鞋",
}

General:new(extension, "wzzz__huatuo", "qun", 3):addSkills { "wzzz__jishi", "wzzz__chuli", "wzzz__qingnang", "jijiu" }
Fk:loadTranslationTable{
  ["wzzz__huatuo"] = "华佗",
  ["#wzzz__huatuo"] = "神医",
  ["illustrator:wzzz__huatuo"] = "琛·美弟奇",

  ["$jijiu_wzzz__huatuo1"] = "救死扶伤，悬壶济世。",
  ["$jijiu_wzzz__huatuo2"] = "妙手仁心，药到病除。",
  ["~wzzz__huatuo"] = "生老病死，命不可违。",
}

General:new(extension, "wzzz2__lvbu", "qun", 5):addSkills{ "wzzz__wushuang", "liyu", "wzzz2__zhanshen" }
Fk:loadTranslationTable{
  ["wzzz2__lvbu"] = "吕布",
  ["#wzzz2__lvbu"] = "最强神话",
  ["illustrator:wzzz2__lvbu"] = "云涯",

  ["$liyu_wzzz2__lvbu1"] = "不论何求，来者不拒！",
  ["$liyu_wzzz2__lvbu2"] = "既受其利，自要依言而行！",
  ["~wzzz2__lvbu"] = "大耳贼！不记辕门射戟之日乎？",
}

General:new(extension, "wzzz__zhanglu", "qun", 3):addSkills{ "wzzz__yishe", "bushi", "midao" }
Fk:loadTranslationTable{
  ["wzzz__zhanglu"] = "张鲁",
  ["#wzzz__zhanglu"] = "政宽教惠",
  ["illustrator:wzzz__zhanglu"] = "alien",

  ["$bushi_wzzz__zhanglu1"] = "争斗永远没有贏家。",
  ["$bushi_wzzz__zhanglu2"] = "和平永远没有输家。",
  ["$midao_wzzz__zhanglu1"] = "恩结天地，法会八荒。",
  ["$midao_wzzz__zhanglu2"] = "行五斗米道，可知暖饱。",
  ["~wzzz__zhanglu"] = "唉，义不敌武，道难御兵。",
}

General:new(extension, "wzzz__xuyou", "qun", 3):addSkills{ "wzzz__chenglue", "wzzz__shicai", "cunmu" }
Fk:loadTranslationTable{
  ["wzzz__xuyou"] = "许攸",
  ["#wzzz__xuyou"] = "毕方矫翼",
  ["illustrator:wzzz__xuyou"] = "猎枭",

  ["$cunmu_wzzz__xuyou1"] = "一寸之目，唯见井底！",
  ["$cunmu_wzzz__xuyou2"] = "寸光见底，目光如豆。",
  ["~wzzz__xuyou"] = "曹阿瞒，你……",
}

General:new(extension, "wzzz__guotupangji", "qun", 3):addSkills { "wzzz__jigong", "shifei" }
Fk:loadTranslationTable{
  ["wzzz__guotupangji"] = "郭图逄纪",
  ["#wzzz__guotupangji"] = "凶蛇两端",
  ["illustrator:wzzz__guotupangji"] = "銘zmy",

  ["$shifei_wzzz__guotupangji1"] = "倘若尔等尽力，曹军营破之久矣！",
  ["$shifei_wzzz__guotupangji2"] = "倘若将士齐心，怎会功亏一篑！",
  ["~wzzz__guotupangji"] = "终是，再无回旋的余地了……",
}

General:new(extension, "wzzz__yanliangwenchou", "qun", 4):addSkills { "wzzz__shuangxiong", "wzzz__xiayong" }
Fk:loadTranslationTable{
  ["wzzz__yanliangwenchou"] = "颜良文丑",
  ["#wzzz__yanliangwenchou"] = "虎狼兄弟",
  ["illustrator:wzzz__yanliangwenchou"] = "错落宇宙",

  ["~wzzz__yanliangwenchou"] = "",
}

General:new(extension, "wzzz__lijue", "qun", 4, 6):addSkills { "wzzz__langxi", "wzzz__yisuan" }
Fk:loadTranslationTable{
  ["wzzz__lijue"] = "李傕",
  ["#wzzz__lijue"] = "奸谋恶勇",
  ["illustrator:wzzz__lijue"] = "君桓文化",

  ["~wzzz__lijue"] = "汝等忘董公之恩乎？呃啊！",
}

General:new(extension, "wzzz__yuanshu", "qun", 4):addSkills { "wzzz__yongsi", "wzzz__weidi" }
Fk:loadTranslationTable{
  ["wzzz__yuanshu"] = "袁术",
  ["#wzzz__yuanshu"] = "仲家帝",
  ["illustrator:wzzz__yuanshu"] = "biou09",

  ["~wzzz__yuanshu"] = "我的蜜水哪里去了？！",
}

General:new(extension, "wzzz__zuoci", "qun", 3):addSkills { "wzzz__huashen", "wzzz__xinsheng" }
Fk:loadTranslationTable{
  ["wzzz__zuoci"] = "左慈",
  ["#wzzz__zuoci"] = "谜之仙人",
  ["illustrator:wzzz__zuoci"] = "吕阳",

  ["~wzzz__zuoci"] = "仙人之逝，魂归九天……",
}

General:new(extension, "wzzz__duyu", "qun", 3):addSkills { "wzzz__sanchen" }
Fk:loadTranslationTable{
  ["wzzz__duyu"] = "杜预",
  ["#wzzz__duyu"] = "文成武德",
  ["illustrator:wzzz__duyu"] = "凡果_殷胄",

  ["~wzzz__duyu"] = "臣珠玑之言，奈何君上弃之如敝履……",
}

--25王战星汉灿烂模式

General:new(extension, "wzzz__zhangxiu", "qun", 4):addSkills { "wzzz__fudi", "wzzz__congjian" }
Fk:loadTranslationTable{
  ["wzzz__zhangxiu"] = "张绣",
  ["#wzzz__zhangxiu"] = "北地枪王",
  ["illustrator:wzzz__zhangxiu"] = "凝聚永恒",

  ["~wzzz__zhangxiu"] = "若失文和，吾将何归？",
}

General:new(extension, "wzzz__huangzu", "qun", 4):addSkills { "wzzz__xishe" }
Fk:loadTranslationTable{
  ["wzzz__huangzu"] = "黄祖",
  ["#wzzz__huangzu"] = "遮山扼江",
  ["illustrator:wzzz__huangzu"] = "YanBai",

  ["~wzzz__huangzu"] = "今日不过是成王败寇，哼！动手吧！",
}

General:new(extension, "wzzz__shixie", "qun", 3):addSkills{ "wzzz__biluan", "wzzz__lixia" }
Fk:loadTranslationTable{
  ["wzzz__shixie"] = "士燮",
  ["#wzzz__shixie"] = "百粤灵欹",
  ["illustrator:wzzz__shixie"] = "磐蒲",

  ["~wzzz__shixie"] = "我这一生，足矣……",
}

General:new(extension, "wzzz__wangyun", "qun", 3):addSkills { "wzzz__jiexuan", "wzzz__zhongliu" }
Fk:loadTranslationTable{
  ["wzzz__wangyun"] = "王允",
  ["#wzzz__wangyun"] = "零圭断璧",
  ["illustrator:wzzz__wangyun"] = "君桓文化",

  ["~wzzz__wangyun"] = "宁死于君，宁死于国，宁死于心。",
}

return extension
