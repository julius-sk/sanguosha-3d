local extension = Package:new("ofl_other")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/ofl_other/skills")

Fk:loadTranslationTable {
  ["ofl_other"] = "线下-官正产品综合",
  ["rom"] = "风花雪月",
  ["sgsh"] = "三国杀·幻",
  ["ofl_ex"] = "线下界",
  ["ofl_wenxin"] = "文心雕龙",
  ["ofl_skzz"] = "时空之战",
  ["ofl_ctzy"] = "承天之弈",
}

local generals = {}

Skill.Confront = "Confront" --对弈技

generals.caesar = General:new(extension, "caesar", "west", 4)
generals.caesar:addSkills { "conqueror" }
generals.caesar.headnote = "LTK 3vs3 Expansion Pack (2013)"
Fk:loadTranslationTable {
  ["caesar"] = "Caesar",
  ["illustrator:caesar"] = "青骑士",
}

generals.ofl__manchong = General:new(extension, "ofl__manchong", "wei", 3)
generals.ofl__manchong:addSkills { "ofl__junxing", "yuce" }
generals.ofl__manchong.headnote = "S0065三国杀一将之魂"
Fk:loadTranslationTable {
  ["ofl__manchong"] = "满宠",
  ["#ofl__manchong"] = "政法兵谋",
  ["illustrator:ofl__manchong"] = "Yi章",
}

generals.ofl3__zhangrang = General:new(extension, "ofl3__zhangrang", "qun", 3)
generals.ofl3__zhangrang:addSkills { "ofl3__taoluan" }
generals.ofl3__zhangrang.headnote = "S0065三国杀一将之魂"
Fk:loadTranslationTable {
  ["ofl3__zhangrang"] = "张让",
  ["#ofl3__zhangrang"] = "窃幸绝禋",
  ["illustrator:ofl3__zhangrang"] = "DH",

  ["~ofl3__zhangrang"] = "何屠夫忘恩负义，怪不得我……",
}

generals.ofl__liuyu = General:new(extension, "ofl__liuyu", "qun", 2)
generals.ofl__liuyu:addSkills { "ofl__zhige", "ofl__zongzuo" }
generals.ofl__liuyu.headnote = "S0065三国杀一将之魂"
Fk:loadTranslationTable {
  ["ofl__liuyu"] = "刘虞",
  ["#ofl__liuyu"] = "甘棠永固",
  ["illustrator:ofl__liuyu"] = "游漫美绘",
}

generals.ofl__xinxianying = General:new(extension, "ofl__xinxianying", "wei", 3, 3, General.Female)
generals.ofl__xinxianying:addSkills { "ofl__zhongjian", "ofl__caishi" }
generals.ofl__xinxianying.headnote = "S0065三国杀一将之魂"
Fk:loadTranslationTable {
  ["ofl__xinxianying"] = "辛宪英",
  ["#ofl__xinxianying"] = "名门智女",
  ["illustrator:ofl__xinxianying"] = "李秀森",
}

generals.ofl__jikang = General:new(extension, "ofl__jikang", "wei", 3)
generals.ofl__jikang:addSkills { "ofl__qingxian", "ofl__juexiang" }
generals.ofl__jikang.headnote = "S0065三国杀一将之魂"
Fk:loadTranslationTable {
  ["ofl__jikang"] = "嵇康",
  ["#ofl__jikang"] = "峻峰孤松",
  ["illustrator:ofl__jikang"] = "太玄工作室",

  ["~ofl__jikang"] = "铮然傲骨，焉能阿附恶逆。",
}

generals.sgsh__nanhualaoxian = General:new(extension, "sgsh__nanhualaoxian", "qun", 3)
generals.sgsh__nanhualaoxian:addSkills { "sgsh__jidao", "sgsh__feisheng", "sgsh__jinghe" }
generals.sgsh__nanhualaoxian.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__nanhualaoxian"] = "南华老仙",
  ["#sgsh__nanhualaoxian"] = "虚步太清",
  ["illustrator:sgsh__nanhualaoxian"] = "鬼画府",

  ["~sgsh__nanhualaoxian"] = "此理闻所未闻，参不透啊。",
}

generals.sgsh__zuoci = General:new(extension, "sgsh__zuoci", "qun", 3)
generals.sgsh__zuoci:addSkills { "sgsh__huashen", "sgsh__xinsheng" }
generals.sgsh__zuoci.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__zuoci"] = "左慈",
  ["#sgsh__zuoci"] = "谜之仙人",
  ["illustrator:sgsh__zuoci"] = "JanusLausDeo",

  ["~sgsh__zuoci"] = "万事，皆有因果。",
}

generals.sgsh__yuji = General:new(extension, "sgsh__yuji", "qun", 3)
generals.sgsh__yuji:addSkills { "sgsh__qianhuan", "sgsh__chanyuan" }
generals.sgsh__yuji.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__yuji"] = "于吉",
  ["#sgsh__yuji"] = "魂绕左右",
  ["illustrator:sgsh__yuji"] = "biou09",
}

generals.sgsh__jianggan = General:new(extension, "sgsh__jianggan", "wei", 3)
generals.sgsh__jianggan:addSkills { "sgsh__daoshu", "weicheng" }
generals.sgsh__jianggan.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__jianggan"] = "蒋干",
  ["#sgsh__jianggan"] = "锋镝悬信",
  ["illustrator:sgsh__jianggan"] = "艾吖",

  ["$weicheng_sgsh__jianggan1"] = "公瑾，吾之诚心，天地可鉴。",
  ["$weicheng_sgsh__jianggan2"] = "遥闻芳烈，故来叙阔。",
  ["~sgsh__jianggan"] = "蔡张之罪，非我之过呀！",
}

generals.sgsh__huaxiong = General:new(extension, "sgsh__huaxiong", "qun", 4)
generals.sgsh__huaxiong:addSkills { "sgsh__yaowu" }
generals.sgsh__huaxiong.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__huaxiong"] = "华雄",
  ["#sgsh__huaxiong"] = "魔将",
  ["illustrator:sgsh__huaxiong"] = "沉睡千年",

  ["~sgsh__huaxiong"] = "错失先机，呃啊！",
}

generals.sgsh__lisu = General:new(extension, "sgsh__lisu", "qun", 3)
generals.sgsh__lisu:addSkills { "sgsh__kuizhul", "sgsh__qiaoyan" }
generals.sgsh__lisu.headnote = "S0096三国杀·幻"
Fk:loadTranslationTable {
  ["sgsh__lisu"] = "李肃",
  ["#sgsh__lisu"] = "魔使",
  ["illustrator:sgsh__lisu"] = "福州明暗",

  ["~sgsh__lisu"] = "见利忘义，必遭天谴。",
}

generals.ofl__godmachao = General:new(extension, "ofl__godmachao", "god", 4)
generals.ofl__godmachao:addSkills { "ofl__shouli", "ofl__hengwu" }
generals.ofl__godmachao.headnote = "神马超道具礼盒"
Fk:loadTranslationTable {
  ["ofl__godmachao"] = "神马超",
  ["#ofl__godmachao"] = "雷挝缚苍",
  ["illustrator:ofl__godmachao"] = "鬼画府",

  ["~ofl__godmachao"] = "以战入圣，贪战而亡。",
}

generals.rom__liuhong = General:new(extension, "rom__liuhong", "qun", 4)
generals.rom__liuhong:addSkills { "rom__zhenglian" }
generals.rom__liuhong.headnote = "S0111风花雪月"
Fk:loadTranslationTable {
  ["rom__liuhong"] = "刘宏",
  ["#rom__liuhong"] = "汉灵帝",
  ["illustrator:rom__liuhong"] = "芝芝不加糖",
}

generals.godjiaxu = General:new(extension, "godjiaxu", "god", 4)
generals.godjiaxu:addSkills { "lianpoj", "zhaoluan" }
generals.godjiaxu.headnote = "S0122三国杀珍藏：热爱（2024珍藏版）"
Fk:loadTranslationTable {
  ["godjiaxu"] = "神贾诩",
  ["#godjiaxu"] = "倒悬云衢",
  ["cv:godjiaxu"] = "酉良（新月杀原创）",
  ["illustrator:godjiaxu"] = "鬼画府",

  ["~godjiaxu"] = "虎兕出于柙，龟玉毁于椟中，谁之过与？",
}

generals.ofl__caojinyu = General:new(extension, "ofl__caojinyu", "wei", 3, 3, General.Female)
generals.ofl__caojinyu:addSkills { "ofl__yuqi", "ofl__shanshen", "ofl__xianjing" }
generals.ofl__caojinyu.headnote = "S0122三国杀珍藏：热爱（2024珍藏版）"
Fk:loadTranslationTable {
  ["ofl__caojinyu"] = "曹金玉",
  ["#ofl__caojinyu"] = "瑞雪纷华",
  ["illustrator:ofl__caojinyu"] = "米糊PU",

  ["~ofl__caojinyu"] = "娘亲，雪人不怕冷吗？",
}

generals.ofl__sunhanhua = General:new(extension, "ofl__sunhanhua", "wu", 3, 3, General.Female)
generals.ofl__sunhanhua:addSkills { "ofl__chongxu", "ofl__miaojian", "ofl__lianhuas" }
generals.ofl__sunhanhua.headnote = "S0122三国杀珍藏：热爱（2024珍藏版）"
Fk:loadTranslationTable {
  ["ofl__sunhanhua"] = "孙寒华",
  ["#ofl__sunhanhua"] = "挣绽的青莲",
  ["illustrator:ofl__sunhanhua"] = "圆子",

  ["~ofl__sunhanhua"] = "身腾紫云天门去，随声赴感佑兆民……",
}

generals.ofl__zhengxuan = General:new(extension, "ofl__zhengxuan", "qun", 3)
generals.ofl__zhengxuan:addSkills { "ofl__zhengjing" }
generals.ofl__zhengxuan.headnote = "S0147欢乐斗地主"
Fk:loadTranslationTable {
  ["ofl__zhengxuan"] = "郑玄",
  ["#ofl__zhengxuan"] = "兼采定道",
  ["illustrator:ofl__zhengxuan"] = "枭瞳",

  ["~ofl__zhengxuan"] = "学海无涯，憾吾生，有涯矣……",
}

generals.ofl__miheng = General:new(extension, "ofl__miheng", "qun", 3)
generals.ofl__miheng:addSkills { "ofl__kuangcai", "mobile__shejian" }
generals.ofl__miheng.headnote = "S0147欢乐斗地主"
Fk:loadTranslationTable {
  ["ofl__miheng"] = "祢衡",
  ["#ofl__miheng"] = "鸷鹗啄孤凤",
  ["illustrator:ofl__miheng"] = "聚一工作室",

  ["$mobile__shejian_ofl__miheng1"] = "强辩无人语，言辞可伤人。",
  ["$mobile__shejian_ofl__miheng2"] = "含兵为剑，傲舌以刃。",
  ["~ofl__miheng"] = "我还有话……要说……",
}

generals.ofl__godlusu = General:new(extension, "ofl__godlusu", "god", 3)
generals.ofl__godlusu:addSkills { "ofl__tamo", "dingzhou", "ofl__zhimeng" }
generals.ofl__godlusu.headnote = "S0162T星汉灿烂：忠武"
Fk:loadTranslationTable {
  ["ofl__godlusu"] = "神鲁肃",
  ["#ofl__godlusu"] = "兴吴之邓禹",
  ["illustrator:ofl__godlusu"] = "吴涛",

  ["$dingzhou_ofl__godlusu1"] = "州土安可长借，肃且亲往取之！",
  ["$dingzhou_ofl__godlusu2"] = "单刀赴会有何惧，心有理义壮三分！",
  ["!ofl__godlusu"] = "雄师待机齐发，成君高帝之业！",
  ["~ofl__godlusu"] = "至尊委以腹心，肃必不负辅主之任。",
}

generals.wm__jiangziya = General:new(extension, "wm__jiangziya", "god", 3)
generals.wm__jiangziya:addSkills { "xingzhou", "lieshen" }
generals.wm__jiangziya.headnote = "S0163TP太平天书"
Fk:loadTranslationTable {
  ["wm__jiangziya"] = "姜子牙",
  ["#wm__jiangziya"] = "武庙主祭",
}

generals.nanjixianweng = General:new(extension, "nanjixianweng", "god", 3)
generals.nanjixianweng:addSkills { "shoufaj", "fuzhao" }
generals.nanjixianweng.headnote = "S0163TP太平天书"
Fk:loadTranslationTable {
  ["nanjixianweng"] = "南极仙翁",
  ["#nanjixianweng"] = "阐教真君",
}

generals.shengongbao = General:new(extension, "shengongbao", "god", 3)
generals.shengongbao:addSkills { "zhuzhou", "yaoxian" }
generals.shengongbao.headnote = "S0163TP太平天书"
Fk:loadTranslationTable {
  ["shengongbao"] = "申公豹",
  ["#shengongbao"] = "道友留步",
}

generals.ofl__godsimayi = General:new(extension, "ofl__godsimayi", "god", 4)
generals.ofl__godsimayi:addSkills { "jilin", "yingyou", "yingtian" }
generals.ofl__godsimayi.headnote = "ZH023星汉灿烂：释武"
Fk:loadTranslationTable {
  ["ofl__godsimayi"] = "神司马懿",
  ["#ofl__godsimayi"] = "鉴往知来",
  ["illustrator:ofl__godsimayi"] = "墨三千",
}

generals.vd__caocao = General:new(extension, "vd__caocao", "wei", 4)
generals.vd__caocao:addSkills { "juebing", "fengxie" }
generals.vd__caocao.headnote = "S0189风云际会"
Fk:loadTranslationTable {
  ["vd__caocao"] = "曹操",
  ["#vd__caocao"] = "奉天从人望",
  ["illustrator:vd__caocao"] = "小罗没想好",
}

generals.es__liubei = General:new(extension, "es__liubei", "shu", 4)
generals.es__liubei:addSkills { "huji", "houfa" }
generals.es__liubei.headnote = "S0189风云际会"
Fk:loadTranslationTable {
  ["es__liubei"] = "刘备",
  ["#es__liubei"] = "仁兵伐无道",
  ["illustrator:es__liubei"] = "荆芥",
}

generals.var__sunquan = General:new(extension, "var__sunquan", "wu", 4)
generals.var__sunquan:addSkills { "zhanlun", "jueyi" }
generals.var__sunquan.headnote = "S0189风云际会"
Fk:loadTranslationTable {
  ["var__sunquan"] = "孙权",
  ["#var__sunquan"] = "年少万兜鍪",
  ["illustrator:var__sunquan"] = "阿诚",
}

generals.ofl__sunshangxiang = General:new(extension, "ofl__sunshangxiang", "shu", 4, 4, General.Female)
generals.ofl__sunshangxiang.subkingdom = "wu"
generals.ofl__sunshangxiang:addSkills { "qiankun" }
generals.ofl__sunshangxiang.headnote = "ZH050龙兴云属：启"
Fk:loadTranslationTable {
  ["ofl__sunshangxiang"] = "孙尚香",
  ["illustrator:ofl__sunshangxiang"] = "小罗没想好",
}

generals.ofl__zhugeguo = General:new(extension, "ofl__zhugeguo", "shu", 3, 3, General.Female)
generals.ofl__zhugeguo:addSkills { "ofl__qirang", "ofl__yuhua" }
generals.ofl__zhugeguo.headnote = "S0197国际服-太虚幻魇"
Fk:loadTranslationTable {
  ["ofl__zhugeguo"] = "诸葛果",
  ["#ofl__zhugeguo"] = "凤阁乘烟",
  ["illustrator:ofl__zhugeguo"] = "夏季和杨杨",

  ["~ofl__zhugeguo"] = "浮华落尽轻似梦，淡看苍生几轮回。",
}

generals.ofl2__caesar = General:new(extension, "ofl2__caesar", "west", 4)
generals.ofl2__caesar:addSkills { "autocracy", "central_authority" }
generals.ofl2__caesar.headnote = "War of the Three Kingdoms: Collector's Edition"
Fk:loadTranslationTable {
  ["ofl2__caesar"] = "Caesar",
  ["#ofl2__caesar"] = "The Uncrowned King",
  ["illustrator:ofl2__caesar"] = "绘绘子酱",
}

generals.ofl__makang = General:new(extension, "ofl__makang", "west", 4)
generals.ofl__makang:addSkills { "advance_west", "horsemanship" }
generals.ofl__makang.headnote = "War of the Three Kingdoms: Collector's Edition"
Fk:loadTranslationTable {
  ["ofl__makang"] = "Mamikonian",
  ["#ofl__makang"] = "Armenian Noble",
  ["illustrator:ofl__makang"] = "绘绘子酱",
}

generals.ofl__macrinus = General:new(extension, "ofl__macrinus", "west", 4)
generals.ofl__macrinus:addSkills { "gladiator" }
generals.ofl__macrinus.headnote = "War of the Three Kingdoms: Collector's Edition"
Fk:loadTranslationTable {
  ["ofl__macrinus"] = "Macrinus",
  ["#ofl__macrinus"] = "Legendary Gladiator",
  ["illustrator:ofl__macrinus"] = "绘绘子酱",
}

generals.ofl__ardashirI = General:new(extension, "ofl__ardashirI", "west", 4)
generals.ofl__ardashirI:addSkills { "sassanid_empire", "pay_tribute" }
generals.ofl__ardashirI.headnote = "War of the Three Kingdoms: Collector's Edition"
Fk:loadTranslationTable {
  ["ofl__ardashirI"] = "Ardashir Ⅰ",
  ["#ofl__ardashirI"] = "Sassanid Founder",
  ["illustrator:ofl__ardashirI"] = "绘绘子酱",
}

generals.godhuangyueying = General:new(extension, "godhuangyueying", "god", 3, 3, General.Female)
generals.godhuangyueying:addSkills { "cangqiao", "shenjih", "huaxiu" }
generals.godhuangyueying.headnote = "S2027三国杀珍藏2026版"
Fk:loadTranslationTable {
  ["godhuangyueying"] = "神黄月英",
  ["#godhuangyueying"] = "卧龙的点睛人",
  ["illustrator:godhuangyueying"] = "鬼画府",
}

generals.ofl_ex__taishici = General:new(extension, "ofl_ex__taishici", "wu", 4)
generals.ofl_ex__taishici:addSkills { "ofl_ex__tianyi", "dangmo" }
generals.ofl_ex__taishici.headnote = "S2027三国杀珍藏2026版"
Fk:loadTranslationTable {
  ["ofl_ex__taishici"] = "界太史慈",
  ["#ofl_ex__taishici"] = "剑鸣不平",
  ["illustrator:ofl_ex__taishici"] = "凝聚永恒",
}

generals.ofl_ex__lusu = General:new(extension, "ofl_ex__lusu", "wu", 3)
generals.ofl_ex__lusu:addSkills { "ofl_ex__haoshi", "ofl_ex__dimeng" }
generals.ofl_ex__lusu.headnote = "S2027三国杀珍藏2026版"
Fk:loadTranslationTable {
  ["ofl_ex__lusu"] = "界鲁肃",
  ["#ofl_ex__lusu"] = "荷檐吐奇",
  ["illustrator:ofl_ex__lusu"] = "凝聚永恒",
}

generals.ofl_ex__jiaxu = General:new(extension, "ofl_ex__jiaxu", "qun", 3)
generals.ofl_ex__jiaxu:addSkills { "ofl_ex__wansha", "ofl_ex__weimu", "luanwu" }
generals.ofl_ex__jiaxu.headnote = "S2027三国杀珍藏2026版"
Fk:loadTranslationTable {
  ["ofl_ex__jiaxu"] = "界贾诩",
  ["#ofl_ex__jiaxu"] = "毒士无双",
  ["illustrator:ofl_ex__jiaxu"] = "匠人绘",
}

generals.ofl_ex__zhanghe = General:new(extension, "ofl_ex__zhanghe", "wei", 4)
generals.ofl_ex__zhanghe:addSkill("ofl_ex__qiaobian")
generals.ofl_ex__zhanghe.headnote = "S2027三国杀珍藏2026版"
Fk:loadTranslationTable {
  ["ofl_ex__zhanghe"] = "界张郃",
  ["#ofl_ex__zhanghe"] = "无定的水虺",
  ["illustrator:ofl_ex__zhanghe"] = "凝聚永恒",
}

generals.ofl__xushi = General:new(extension, "ofl__xushi", "wu", 3, 3, General.Female)
generals.ofl__xushi:addSkills { "longchen", "tianqi" }
generals.ofl__xushi.headnote = "三国杀武器道具系列-SP徐氏"
Fk:loadTranslationTable {
  ["ofl__xushi"] = "徐氏",
  ["#ofl__xushi"] = "江魂龙渊",
  ["illustrator:ofl__xushi"] = "丝葱",
}

generals.ofl_wenxin__caocao = General:new(extension, "ofl_wenxin__caocao", "wei", 4)
generals.ofl_wenxin__caocao:addSkills { "kejie", "hongqi" }
generals.ofl_wenxin__caocao.headnote = "ZH062星汉灿烂·东临"
Fk:loadTranslationTable {
  ["ofl_wenxin__caocao"] = "曹操",
  ["#ofl_wenxin__caocao"] = "东临碣石",
  ["illustrator:ofl_wenxin__caocao"] = "鬼画府",
}

generals.ofl__zhenji = General:new(extension, "ofl__zhenji", "wei", 3, 3, General.Female)
generals.ofl__zhenji:addSkills { "ofl__luoshen", "ofl__qingguo" }
generals.ofl__zhenji.headnote = "ZH051龙兴云属：婉"
Fk:loadTranslationTable {
  ["ofl__zhenji"] = "甄姬",
  ["illustrator:ofl__zhenji"] = "木美人",
}

generals.ofl_ex__xiaoqiao = General:new(extension, "ofl_ex__xiaoqiao", "wu", 3, 3, General.Female)
generals.ofl_ex__xiaoqiao:addSkills { "ofl_ex__tianxiang", "ofl_ex__hongyan" }
generals.ofl_ex__xiaoqiao.headnote = "S0217雁翎耀光·风动"
Fk:loadTranslationTable {
  ["ofl_ex__xiaoqiao"] = "界小乔",
  ["#ofl_ex__xiaoqiao"] = "秋水并蒂",
  ["illustrator:ofl_ex__xiaoqiao"] = "月月鸟",
}

generals.ofl_ex__yuji = General:new(extension, "ofl_ex__yuji", "qun", 3)
generals.ofl_ex__yuji:addSkills { "ofl_ex__guhuo" }
generals.ofl_ex__yuji.headnote = "S0218雁翎耀光·风止"
Fk:loadTranslationTable {
  ["ofl_ex__yuji"] = "界于吉",
  ["#ofl_ex__yuji"] = "江东的福神",
  ["illustrator:ofl_ex__yuji"] = "月月鸟",
}

generals.ofl_ex__dianwei = General:new(extension, "ofl_ex__dianwei", "wei", 5)
generals.ofl_ex__dianwei:addSkills { "ofl_ex__qiangxi" }
generals.ofl_ex__dianwei.headnote = "S0221雁翎耀光·炽火"
Fk:loadTranslationTable {
  ["ofl_ex__dianwei"] = "界典韦",
  ["#ofl_ex__dianwei"] = "戟贯数人",
  ["illustrator:ofl_ex__dianwei"] = "月月鸟",
}

generals.ofl_ex__pangtong = General:new(extension, "ofl_ex__pangtong", "shu", 3)
generals.ofl_ex__pangtong:addSkills { "xiangxing", "ofl_ex__lianhuan", "ofl_ex__niepan" }
generals.ofl_ex__pangtong.headnote = "S0222雁翎耀光·煴火"
Fk:loadTranslationTable {
  ["ofl_ex__pangtong"] = "界庞统",
  ["#ofl_ex__pangtong"] = "南州冠冕",
  ["illustrator:ofl_ex__pangtong"] = "月月鸟",
}

generals.ofl2__liuhong = General:new(extension, "ofl2__liuhong", "qun", 4)
generals.ofl2__liuhong:addSkills { "yujue", "tuxing", "zhangmu" }
generals.ofl2__liuhong.headnote = "S0213三国杀不臣之君"
Fk:loadTranslationTable{
  ["ofl2__liuhong"] = "刘宏",
  ["#ofl2__liuhong"] = "汉灵帝",
  ["illustrator:ofl2__liuhong"] = "亮仔",
}

generals.ofl2__dongzhuo = General:new(extension, "ofl2__dongzhuo", "qun", 6)
generals.ofl2__dongzhuo:addSkills { "zhagong", "xionglu", "benghuai", "sinve" }
generals.ofl2__dongzhuo.headnote = "S0213三国杀不臣之君"
Fk:loadTranslationTable {
  ["ofl2__dongzhuo"] = "董卓",
  ["#ofl2__dongzhuo"] = "暴虐魔主",
  ["illustrator:ofl2__dongzhuo"] = "秋呆呆",
}

generals.ofl2__zhangjiao = General:new(extension, "ofl2__zhangjiao", "qun", 3)
generals.ofl2__zhangjiao:addSkills { "ol_ex__leiji", "ol_ex__guidao", "bizhong" }
generals.ofl2__zhangjiao.headnote = "S0213三国杀不臣之君"
Fk:loadTranslationTable {
  ["ofl2__zhangjiao"] = "张角",
  ["#ofl2__zhangjiao"] = "天公将军",
  ["illustrator:ofl2__zhangjiao"] = "凡果",
}

generals.ofl_wenxin__caozhi = General:new(extension, "ofl_wenxin__caozhi", "wei", 4)
generals.ofl_wenxin__caozhi:addSkills { "huamao", "qishen" }
generals.ofl_wenxin__caozhi.headnote = "ZH074T星汉灿烂·惊梦"
Fk:loadTranslationTable {
  ["ofl_wenxin__caozhi"] = "曹植",
  ["#ofl_wenxin__caozhi"] = "白马饰金羁",
  ["illustrator:ofl_wenxin__caozhi"] = "鬼画府",
}

generals.ofl_wenxin__zhonghui = General:new(extension, "ofl_wenxin__zhonghui", "wei", 4)
generals.ofl_wenxin__zhonghui:addSkills { "zhenggong", "ofl_wenxin__quanji", "baijiang", "ofl_wenxin__zili" }
generals.ofl_wenxin__zhonghui.headnote = "ZH074T星汉灿烂·惊梦"
Fk:loadTranslationTable {
  ["ofl_wenxin__zhonghui"] = "钟会",
  ["#ofl_wenxin__zhonghui"] = "桀骜的野心家",
  ["illustrator:ofl_wenxin__zhonghui"] = "鬼画府",
}

generals.ofl_ex__zhurong = General:new(extension, "ofl_ex__zhurong", "shu", 4, 4, General.Female)
generals.ofl_ex__zhurong:addSkills { "ofl_ex__lieren", "ofl_ex__juxiang" }
generals.ofl_ex__zhurong.headnote = "S0223雁翎耀光·恶林"
Fk:loadTranslationTable {
  ["ofl_ex__zhurong"] = "界祝融",
  ["#ofl_ex__zhurong"] = "刺美人",
  ["illustrator:ofl_ex__zhurong"] = "月月鸟",
}

generals.ofl_ex__xuhuang = General:new(extension, "ofl_ex__xuhuang", "wei", 4)
generals.ofl_ex__xuhuang:addSkills { "ofl_ex__duanliang", "zier" }
generals.ofl_ex__xuhuang.headnote = "S0224雁翎耀光·繁林"
Fk:loadTranslationTable {
  ["ofl_ex__xuhuang"] = "界徐晃",
  ["#ofl_ex__xuhuang"] = "公明大义",
  ["illustrator:ofl_ex__xuhuang"] = "月月鸟",
}

generals.ofl_skzz__caocao = General:new(extension, "ofl_skzz__caocao", "wei", 4)
generals.ofl_skzz__caocao:addSkills { "ofl_skzz__jianxiong", "hujia" }
generals.ofl_skzz__caocao.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__caocao"] = "曹操",
  ["#ofl_skzz__caocao"] = "马年限定",
  ["illustrator:ofl_skzz__caocao"] = "三眼皮猴的万宝路",

  ["$hujia_ofl_skzz__caocao1"] = "惜吾良仕，才如天骥！",
  ["$hujia_ofl_skzz__caocao2"] = "赞吾猛将，皆如烈马！",
  ["!ofl_skzz__caocao"] = "御八骏以游宇内兮，感四海之所归！",
  ["~ofl_skzz__caocao"] = "老马识途，携吾尸骨，回吾故乡。",
}

generals.ofl_skzz__simayi = General:new(extension, "ofl_skzz__simayi", "wei", 3)
generals.ofl_skzz__simayi:addSkills { "ofl_skzz__guicai", "ex__fankui" }
generals.ofl_skzz__simayi.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__simayi"] = "司马懿",
  ["#ofl_skzz__simayi"] = "月下瑶情",
  ["illustrator:ofl_skzz__simayi"] = "木美人",

  ["$ex__fankui_ofl_skzz__simayi1"] = "情思寄青鸟，再见卿容兮倾我心。",
  ["$ex__fankui_ofl_skzz__simayi2"] = "伊人在溯流，一见窈窕兮自好逑。",
  ["~ofl_skzz__simayi"] = "此世得卿，来生来世亦连理。",
}

generals.ofl_skzz__xiahoudun = General:new(extension, "ofl_skzz__xiahoudun", "wei", 4)
generals.ofl_skzz__xiahoudun:addSkills { "ofl_skzz__ganglie", "ex__qingjian" }
generals.ofl_skzz__xiahoudun.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__xiahoudun"] = "夏侯惇",
  ["#ofl_skzz__xiahoudun"] = "万难不辞",
  ["illustrator:ofl_skzz__xiahoudun"] = "聚一_墨三千",

  ["$ex__qingjian_ofl_skzz__xiahoudun1"] = "不畏舍睛之痛，何吝珠玉之财！",
  ["$ex__qingjian_ofl_skzz__xiahoudun2"] = "克俭方成大器，剑砺始得青锋！",
  ["~ofl_skzz__xiahoudun"] = "败军之将，何谈厌伤之勇……",
}

generals.ofl_skzz__zhangliao = General:new(extension, "ofl_skzz__zhangliao", "wei", 4)
generals.ofl_skzz__zhangliao:addSkills { "ofl_skzz__tuxi" }
generals.ofl_skzz__zhangliao.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__zhangliao"] = "张辽",
  ["#ofl_skzz__zhangliao"] = "奋勇破敌",
  ["illustrator:ofl_skzz__zhangliao"] = "Thinking",

  ["~ofl_skzz__zhangliao"] = "张辽，告退了……",
}

generals.ofl_skzz__xuchu = General:new(extension, "ofl_skzz__xuchu", "wei", 4)
generals.ofl_skzz__xuchu:addSkills { "ofl_skzz__luoyi" }
generals.ofl_skzz__xuchu.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__xuchu"] = "许褚",
  ["#ofl_skzz__xuchu"] = "咆虎熔金",
  ["illustrator:ofl_skzz__xuchu"] = "鬼画府",

  ["~ofl_skzz__xuchu"] = "这力量还需要加练！",
}

generals.ofl_skzz__guojia = General:new(extension, "ofl_skzz__guojia", "wei", 3)
generals.ofl_skzz__guojia:addSkills { "ofl_skzz__tiandu", "ex__yiji" }
generals.ofl_skzz__guojia.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__guojia"] = "郭嘉",
  ["#ofl_skzz__guojia"] = "谋定天下",
  ["illustrator:ofl_skzz__guojia"] = "木美人",

  ["$ex__yiji_ofl_skzz__guojia1"] = "大道至理，只可意会，不可言传。",
  ["$ex__yiji_ofl_skzz__guojia2"] = "我已，有所顿悟。",
  ["~ofl_skzz__guojia"] = "天劫降临……我大限将至……",
}

generals.ofl_skzz__zhenji = General:new(extension, "ofl_skzz__zhenji", "wei", 3, 3, General.Female)
generals.ofl_skzz__zhenji:addSkills { "ofl_skzz__qingguo", "ofl_skzz__luoshen" }
generals.ofl_skzz__zhenji.headnote = "ZH097天下归心：壮誓"
Fk:loadTranslationTable {
  ["ofl_skzz__zhenji"] = "甄姬",
  ["#ofl_skzz__zhenji"] = "虚拟天团",
  ["illustrator:ofl_skzz__zhenji"] = "木美人",

  ["~ofl_skzz__zhenji"] = "感鸾鹥之特栖兮，悲淑人之稀合。",
}

generals.ofl__nailong = General:new(extension, "ofl__nailong", "god", 4)
generals.ofl__nailong:addSkills { "juhua", "zhenglong" }
generals.ofl__nailong.headnote = "S0233奶龙三国杀"
Fk:loadTranslationTable {
  ["ofl__nailong"] = "奶龙",
  ["#ofl__nailong"] = "我才是",
  ["illustrator:ofl__nailong"] = "S.I.",
}

generals.liubeiguanyuzhangfei = General:new(extension, "liubeiguanyuzhangfei", "shu", 4)
generals.liubeiguanyuzhangfei:addSkills { "jieyil", "kuanghan" }
generals.liubeiguanyuzhangfei.headnote = "S0236临江仙（无锡影视城联动）"
Fk:loadTranslationTable {
  ["liubeiguanyuzhangfei"] = "刘备关羽张飞",
  ["#liubeiguanyuzhangfei"] = "三国城桃园结义",
  ["illustrator:liubeiguanyuzhangfei"] = "墨心绘意",
}

generals.ofl_wenxin__caopi = General:new(extension, "ofl_wenxin__caopi", "wei", 3)
generals.ofl_wenxin__caopi:addSkills { "yishic", "nianjun", "qianqian" }
generals.ofl_wenxin__caopi.headnote = "ZH0107T星汉灿烂·点唇"
Fk:loadTranslationTable {
  ["ofl_wenxin__caopi"] = "曹丕",
  ["#ofl_wenxin__caopi"] = "秋风萧瑟",
  ["illustrator:ofl_wenxin__caopi"] = "小罗没想好",
}

generals.ofl_ex__caiwenji = General:new(extension, "ofl_ex__caiwenji", "qun", 3, 3, General.Female)
generals.ofl_ex__caiwenji:addSkills { "ofl_ex__duanchang", "ofl_ex__beige" }
generals.ofl_ex__caiwenji.headnote = "S0245雁翎耀光·山幽"
Fk:loadTranslationTable {
  ["ofl_ex__caiwenji"] = "界蔡文姬",
  ["#ofl_ex__caiwenji"] = "别子归汉",
  ["illustrator:ofl_ex__caiwenji"] = "张油菜",
}

generals.ofl_ex__sunce = General:new(extension, "ofl_ex__sunce", "wu", 4)
generals.ofl_ex__sunce:addSkills { "ofl_ex__jiang", "ofl_ex__hunzi", "ofl_ex__zhiba" }
generals.ofl_ex__sunce.headnote = "S0246雁翎耀光·山啸"
Fk:loadTranslationTable {
  ["ofl_ex__sunce"] = "界孙策",
  ["#ofl_ex__sunce"] = "翻江倒海",
  ["illustrator:ofl_ex__sunce"] = "张油菜",
}

generals.ofl2__diaochan = General:new(extension, "ofl2__diaochan", "qun", 3, 3, General.Female)
generals.ofl2__diaochan:addSkills { "ofl2__biyue", "ofl2__lijian" }
generals.ofl2__diaochan.headnote = "ZH114龙兴云属：魅"
Fk:loadTranslationTable {
  ["ofl2__diaochan"] = "貂蝉",
  ["illustrator:ofl2__diaochan"] = "depp",
}

generals.zhongkui = General:new(extension, "zhongkui", "qun", 4)
generals.zhongkui:addSkills { "ofl_qg__xiongxiang", "ofl_qg__liegui", "ofl_qg__shimo" }
generals.zhongkui.headnote = "S0238三国杀：驱鬼逐邪"
Fk:loadTranslationTable{
  ["zhongkui"] = "钟馗",
  ["#zhongkui"] = "驱鬼逐邪",
  ["illustrator:zhongkui"] = "小罗没想好",
}

generals.ofl2__godzhangjiao = General:new(extension, "ofl2__godzhangjiao", "god", 3)
generals.ofl2__godzhangjiao:addSkills { "yuanlin", "kuanglei", "qiongshan" }
generals.ofl2__godzhangjiao.headnote = "S0241纵横九州·甲子蚑鸣"
Fk:loadTranslationTable{
  ["ofl2__godzhangjiao"] = "神张角",
  ["#ofl2__godzhangjiao"] = "神临天劫",
  ["illustrator:ofl2__godzhangjiao"] = "张油菜",
}

generals.ofl_ctzy__sunquan = General:new(extension, "ofl_ctzy__sunquan", "wu", 4)
generals.ofl_ctzy__sunquan:addSkills { "ex__zhiheng", "ol_ex__jiuyuan", "caishis" }
generals.ofl_ctzy__sunquan.headnote = "ZH128T承天之弈-共承天地主帅主题礼盒"
Fk:loadTranslationTable{
  ["ofl_ctzy__sunquan"] = "孙权",
  ["#ofl_ctzy__sunquan"] = "共承天地",
  ["illustrator:ofl_ctzy__sunquan"] = "云涯",
}

generals.ofl_ctzy__bulianshi = General:new(extension, "ofl_ctzy__bulianshi", "wu", 3, 3, General.Female)
generals.ofl_ctzy__bulianshi:addSkills { "m_ex__anxu", "zhuiyi", "jiusib" }
generals.ofl_ctzy__bulianshi.headnote = "ZH128T承天之弈-共承天地主帅主题礼盒"
Fk:loadTranslationTable{
  ["ofl_ctzy__bulianshi"] = "步练师",
  ["#ofl_ctzy__bulianshi"] = "共承天地",
  ["illustrator:ofl_ctzy__bulianshi"] = "云涯",
}

generals.ofl_ex__wangji = General:new(extension, "ofl_ex__wangji", "wei", 3)
generals.ofl_ex__wangji:addSkills { "ofl_ex__qizhi", "ofl_ex__jinqu" }
generals.ofl_ex__wangji.headnote = "S0250雁翎耀光·阴壑"
Fk:loadTranslationTable{
  ["ofl_ex__wangji"] = "界王基",
  ["#ofl_ex__wangji"] = "独克之威",
  ["illustrator:ofl_ex__wangji"] = "小刀",
}

generals.ofl_ex__sunliang = General:new(extension, "ofl_ex__sunliang", "wu", 3)
generals.ofl_ex__sunliang:addSkills { "ofl_ex__kuizhu", "ofl_ex__chezheng", "ofl_ex__lijun" }
generals.ofl_ex__sunliang.headnote = "S0249雁翎耀光·阴晦"
Fk:loadTranslationTable{
  ["ofl_ex__sunliang"] = "界孙亮",
  ["#ofl_ex__sunliang"] = "谋诛权臣",
  ["illustrator:ofl_ex__sunliang"] = "张油菜",
}

generals.liyis = General:new(extension, "liyis", "shu", 3)
generals.liyis:addSkills { "jiegua", "dingbu", "yinshan" }
generals.liyis.headnote = "S0256三国杀·战场争锋"
Fk:loadTranslationTable{
  ["liyis"] = "李意",
  ["#liyis"] = "通晓玄机",
  ["illustrator:liyis"] = "朱朱",
}

generals.ofl_ctzy__caocao = General:new(extension, "ofl_ctzy__caocao", "wei", 4)
generals.ofl_ctzy__caocao:addSkills { "ex__jianxiong", "hujia", "yuwu" }
generals.ofl_ctzy__caocao.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__caocao"] = "曹操",
  ["#ofl_ctzy__caocao"] = "布将为子",
  ["illustrator:ofl_ctzy__caocao"] = "小罗没想好",
}

generals.ofl_ctzy__simayi = General:new(extension, "ofl_ctzy__simayi", "wei", 3)
generals.ofl_ctzy__simayi:addSkills { "ex__guicai", "ex__fankui", "shitian" }
generals.ofl_ctzy__simayi.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__simayi"] = "司马懿",
  ["#ofl_ctzy__simayi"] = "布将为子",
  ["illustrator:ofl_ctzy__simayi"] = "鬼画府",
}

generals.ofl_ctzy__guojia = General:new(extension, "ofl_ctzy__guojia", "wei", 3)
generals.ofl_ctzy__guojia:addSkills { "tiandu", "ex__yiji", "dingtian" }
generals.ofl_ctzy__guojia.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__guojia"] = "郭嘉",
  ["#ofl_ctzy__guojia"] = "布将为子",
  ["illustrator:ofl_ctzy__guojia"] = "鬼画府",
}

generals.ofl_ctzy__liubei = General:new(extension, "ofl_ctzy__liubei", "shu", 4)
generals.ofl_ctzy__liubei:addSkills { "ex__rende", "jijiang", "zhaowei" }
generals.ofl_ctzy__liubei.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__liubei"] = "刘备",
  ["#ofl_ctzy__liubei"] = "布将为子",
  ["illustrator:ofl_ctzy__liubei"] = "鬼画府",
}

generals.ofl_ctzy__huangyueying = General:new(extension, "ofl_ctzy__huangyueying", "shu", 3, 3, General.Female)
generals.ofl_ctzy__huangyueying:addSkills { "ex__jizhi", "ex__qicai", "xianlv" }
generals.ofl_ctzy__huangyueying.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__huangyueying"] = "黄月英",
  ["#ofl_ctzy__huangyueying"] = "布将为子",
  ["illustrator:ofl_ctzy__huangyueying"] = "荆芥",
}

generals.ofl_ctzy__sunshangxiang = General:new(extension, "ofl_ctzy__sunshangxiang", "wu", 3, 3, General.Female)
generals.ofl_ctzy__sunshangxiang:addSkills { "ex__jieyin", "xiaoji", "shangwu" }
generals.ofl_ctzy__sunshangxiang.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__sunshangxiang"] = "孙尚香",
  ["#ofl_ctzy__sunshangxiang"] = "布将为子",
  ["illustrator:ofl_ctzy__sunshangxiang"] = "小罗没想好",
}

generals.ofl_ctzy__lvbu = General:new(extension, "ofl_ctzy__lvbu", "qun", 5)
generals.ofl_ctzy__lvbu:addSkills { "wushuang", "liyu", "fuxil" }
generals.ofl_ctzy__lvbu.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__lvbu"] = "吕布",
  ["#ofl_ctzy__lvbu"] = "布将为子",
  ["illustrator:ofl_ctzy__lvbu"] = "鬼画府",
}

generals.ofl_ctzy__diaochan = General:new(extension, "ofl_ctzy__diaochan", "qun", 3, 3, General.Female)
generals.ofl_ctzy__diaochan:addSkills { "lijian", "ex__biyue", "meixin" }
generals.ofl_ctzy__diaochan.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__diaochan"] = "貂蝉",
  ["#ofl_ctzy__diaochan"] = "布将为子",
  ["illustrator:ofl_ctzy__diaochan"] = "云涯",
}

generals.ofl_ctzy__yuanshao = General:new(extension, "ofl_ctzy__yuanshao", "qun", 4)
generals.ofl_ctzy__yuanshao:addSkills { "ol_ex__luanji", "ol_ex__xueyi", "funu" }
generals.ofl_ctzy__yuanshao.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__yuanshao"] = "袁绍",
  ["#ofl_ctzy__yuanshao"] = "布将为子",
  ["illustrator:ofl_ctzy__yuanshao"] = "小罗没想好",
}

generals.ofl_ctzy__huaxiong = General:new(extension, "ofl_ctzy__huaxiong", "qun", 6)
generals.ofl_ctzy__huaxiong:addSkills { "ol_ex__yaowu", "shizhan", "xiaoxih" }
generals.ofl_ctzy__huaxiong.headnote = "ZH126T承天之弈：逆天命澜-补充包"
Fk:loadTranslationTable{
  ["ofl_ctzy__huaxiong"] = "华雄",
  ["#ofl_ctzy__huaxiong"] = "布将为子",
  ["illustrator:ofl_ctzy__huaxiong"] = "鬼画府",
}

Fk:loadTranslationTable {
  ["ofl2__caozhi"] = "曹植",
  ["#ofl2__caozhi"] = "落神威",
  ["illustrator:ofl2__caozhi"] = "鬼画府",

  ["luoshenc"] = "落神",
  [":luoshenc"] = "当其他角色因刷新或替换而弃置神威技牌时，你可以说出本局游戏中你未说过的任意一句曹植皮肤台词，"..
  "若你说对，你获得之井可以替换自己的神威技，否则你失去1点体力。",
  ["jiuwei"] = "酒威",
  [":jiuwei"] = "你最多同时拥有3个神威技：你的神威技牌可以当【酒】使用。",
}

generals.ofl3__dongzhuo = General:new(extension, "ofl3__dongzhuo", "qun", 5)
generals.ofl3__dongzhuo:addSkills { "ofl__guangyong", "ofl__juchui" }
generals.ofl3__dongzhuo.headnote = "S0254三国杀：神威大乱斗"
Fk:loadTranslationTable {
  ["ofl3__dongzhuo"] = "威董卓",
  ["#ofl3__dongzhuo"] = "魔震西凉",
  ["illustrator:ofl3__dongzhuo"] = "",

  ["~ofl3__dongzhuo"] = "中原，我董卓来也！",
}

generals.ofl_ex__zhugezhan = General:new(extension, "ofl_ex__zhugezhan", "shu", 3)
generals.ofl_ex__zhugezhan:addSkills { "ofl_ex__zuilun", "ofl_ex__fuyin" }
generals.ofl_ex__zhugezhan.headnote = "S0雁翎耀光·雷寂"
Fk:loadTranslationTable{
  ["ofl_ex__zhugezhan"] = "界诸葛瞻",
  ["#ofl_ex__zhugezhan"] = "忠义继武侯",
  ["illustrator:ofl_ex__zhugezhan"] = "小刀",
}

generals.ofl_ex__lukang = General:new(extension, "ofl_ex__lukang", "wu", 4)
generals.ofl_ex__lukang:addSkills { "ofl_ex__qianjie", "ofl_ex__jueyan", "ofl_ex__poshi" }
generals.ofl_ex__lukang.headnote = "S0雁翎耀光·雷鸣"
Fk:loadTranslationTable{
  ["ofl_ex__lukang"] = "界陆抗",
  ["#ofl_ex__lukang"] = "堰决之奇谋",
  ["illustrator:ofl_ex__lukang"] = "克里斯",
}

return extension
