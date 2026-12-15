local extension = Package:new("mobile_mougong")
extension.extensionName = "mobile"

extension:loadSkillSkelsByPath("./packages/mobile/pkg/mobile_mougong/skills")

Fk:loadTranslationTable{
  ["mobile_mougong"] = "手杀-谋攻篇",
  ["mou"] = "谋",
}

General:new(extension, "mou__daqiao", "wu", 3, 3, General.Female):addSkills { "mou__guose", "mou__liuli" }
Fk:loadTranslationTable{
  ["mou__daqiao"] = "谋大乔",
  ["#mou__daqiao"] = "矜持之花",
	["illustrator:mou__daqiao"] = "鬼画府",

  ["~mou__daqiao"] = "此心无可依，惟有泣别离……",
}

General:new(extension, "mou__caocao", "wei", 4):addSkills { "mou__jianxiong", "mou__qingzheng", "mou__hujia" }
Fk:loadTranslationTable{
  ["mou__caocao"] = "谋曹操",
  ["#mou__caocao"] = "魏武大帝",
	["illustrator:mou__caocao"] = "鬼画府",

  ["~mou__caocao"] = "狐死归首丘，故乡安可忘……",
}

General:new(extension, "mou__sunquan", "wu", 4):addSkills { "mou__zhiheng", "mou__tongye", "mou__jiuyuan" }
Fk:loadTranslationTable{
  ["mou__sunquan"] = "谋孙权",
  ["#mou__sunquan"] = "江东大帝",
	["illustrator:mou__sunquan"] = "鬼画府",

  ["~mou__sunquan"] = "风急举发，命不久矣……",
}

General:new(extension, "mou__zhouyu", "wu", 3):addSkills { "mou__yingzi", "mou__fanjian" }
Fk:loadTranslationTable{
  ["mou__zhouyu"] = "谋周瑜",
  ["#mou__zhouyu"] = "江淮之杰",
	["illustrator:mou__zhouyu"] = "鬼画府",

  ["~mou__zhouyu"] = "瑜虽不惧曹军，但惧白驹过隙……",
}

General:new(extension, "mou__zhenji", "wei", 3, 3, General.Female):addSkills { "mou__luoshen", "qingguo" }
Fk:loadTranslationTable{
  ["mou__zhenji"] = "谋甄姬",
  ["#mou__zhenji"] = "薄幸幽兰",
	["illustrator:mou__zhenji"] = "匠人绘",

  ["$qingguo_mou__zhenji1"] = "凌波荡兮微步，香罗袜兮生尘。",
  ["$qingguo_mou__zhenji2"] = "辛夷展兮修裙，紫藤舒兮绣裳。",

  ["~mou__zhenji"] = "秀目回兮难得，徒逍遥兮莫离……",
}

General:new(extension, "mou__liubei", "shu", 4):addSkills { "mou__rende", "mou__zhangwu", "mou__jijiang" }
Fk:loadTranslationTable{
  ["mou__liubei"] = "谋刘备",
  ["#mou__liubei"] = "雄才盖世",
	["illustrator:mou__liubei"] = "君桓文化",

  ["~mou__liubei"] = "汉室之兴，皆仰望丞相了……",
}

General:new(extension, "mou__wolong", "shu", 3):addSkills { "mou__huoji", "mou__kanpo" }
Fk:loadTranslationTable{
  ["mou__wolong"] = "谋卧龙诸葛亮",
  ["#mou__wolong"] = "忠武侯",
	["illustrator:mou__wolong"] = "鬼画府",

  ["~mou__wolong"] = "纵具地利，不得天时亦难胜也……",
}

local zhugeliang = General:new(extension, "mou__zhugeliang", "shu", 3)
zhugeliang.hidden = true
zhugeliang:addSkills { "mou__guanxing", "mou__kongcheng" }
Fk:loadTranslationTable{
  ["mou__zhugeliang"] = "谋诸葛亮",
  ["illustrator:mou__zhugeliang"] = "MUMU",

  ["~mou__zhugeliang"] = "琴焚身陨，功败垂成啊……",
}

General:new(extension, "mou__xunyu", "wei", 3):addSkills { "mou__quhu", "mou__jieming" }
Fk:loadTranslationTable{
  ["mou__xunyu"] = "谋荀彧",
  ["#mou__xunyu"] = "王佐之才",
	["illustrator:mou__xunyu"] = "君桓文化",

  ["~mou__xunyu"] = "北风化王境，空萦荀令香……",
}

General:new(extension, "mou__zhangjiao", "qun", 3):addSkills { "mou__leiji", "mou__guidao", "mou__huangtian" }
Fk:loadTranslationTable{
  ["mou__zhangjiao"] = "谋张角",
  ["#mou__zhangjiao"] = "驱雷掣电",
	["illustrator:mou__zhangjiao"] = "西国红云",

  ["~mou__zhangjiao"] = "只叹未能覆汉，徒失天时……",
}

General:new(extension, "mou__liubiao", "qun", 3):addSkills { "mou__zishou", "mou__zongshi" }
Fk:loadTranslationTable{
  ["mou__liubiao"] = "谋刘表",
  ["#mou__liubiao"] = "跨蹈汉南",

  ["~mou__liubiao"] = "我死之后，只望荆州仍然安定。",
}

General:new(extension, "mou__jiaxu", "qun", 3):addSkills { "mou__wansha", "mou__weimu", "mou__luanwu" }
Fk:loadTranslationTable{
  ["mou__jiaxu"] = "谋贾诩",
  ["#mou__jiaxu"] = "计深似海",
  ["illustrator:mou__jiaxu"] = "凝聚永恒",

  ["~mou__jiaxu"] = "踽踽黄泉，与吾行事又有何异？",
}

General:new(extension, "mou__guoyouzhi", "shu", 3):addSkills { "bique", "zhongchun" }
Fk:loadTranslationTable{
  ["mou__guoyouzhi"] = "谋郭攸之",
  ["#mou__guoyouzhi"] = "性顺志忠",

  ["~mou__guoyouzhi"] = "空余辅政之能，未有治恶之力啊。",
}

General:new(extension, "mou__machao", "shu", 4):addSkills { "mashu", "mou__tieji" }
Fk:loadTranslationTable{
  ["mou__machao"] = "谋马超",
  ["#mou__machao"] = "阻戎负勇",
  ["illustrator:mou__machao"] = "聚一工作室",

  ["~mou__machao"] = "父兄妻儿具丧，吾有何面目活于世间……",
}

General:new(extension, "mou__fazheng", "shu", 3):addSkills { "mou__xuanhuo", "mou__enyuan" }
Fk:loadTranslationTable{
  ["mou__fazheng"] = "谋法正",
  ["#mou__fazheng"] = "经学思谋",
  ["illustrator:mou__fazheng"] = "凝聚永恒",

  ["~mou__fazheng"] = "蜀翼双折，吾主王业，就靠孔明了……",
}

General:new(extension, "mou__diaochan", "qun", 3, 3, General.Female):addSkills { "mou__lijian", "mou__biyue" }
Fk:loadTranslationTable{
  ["mou__diaochan"] = "谋貂蝉",
  ["#mou__diaochan"] = "绝世的舞姬",
  ["illustrator:mou__diaochan"] = "匠人绘",

  ["~mou__diaochan"] = "终不负阿父之托……",
}

General:new(extension, "mou__chengong", "qun", 3):addSkills { "mou__mingce", "mou__zhichi" }
Fk:loadTranslationTable{
  ["mou__chengong"] = "谋陈宫",
  ["#mou__chengong"] = "刚直壮烈",
  ["illustrator:mou__chengong"] = "铁杵",

  ["~mou__chengong"] = "何必多言！宫唯求一死……",
}

General:new(extension, "mou__pangtong", "shu", 3):addSkills { "mou__lianhuan", "mou__niepan" }
Fk:loadTranslationTable{
  ["mou__pangtong"] = "谋庞统",
  ["#mou__pangtong"] = "铁索连舟",
	["illustrator:mou__pangtong"] = "铁杵",

  ["~mou__pangtong"] = "落凤坡，果真为我葬身之地……",
}

General:new(extension, "mou__xuhuang", "wei", 4):addSkills { "mou__duanliang", "mou__shipo" }
Fk:loadTranslationTable{
  ["mou__xuhuang"] = "谋徐晃",
  ["#mou__xuhuang"] = "径行截辎",
	["illustrator:mou__xuhuang"] = "颜柏",

  ["~mou__xuhuang"] = "为主效劳，何畏生死……",
}

General:new(extension, "mou__zhanghe", "wei", 4):addSkills { "mou__qiaobian", "mou__liaoshi" }
Fk:loadTranslationTable{
  ["mou__zhanghe"] = "谋张郃",
  ["#mou__zhanghe"] = "变数尽展",
	["illustrator:mou__zhanghe"] = "匠人绘",

  ["~mou__zhanghe"] = "未料竟中孔明之计……",
}

General:new(extension, "mou__ganning", "wu", 4):addSkills { "mou__qixi", "mou__fenwei" }
Fk:loadTranslationTable{
  ["mou__ganning"] = "谋甘宁",
  ["#mou__ganning"] = "兴王定霸",
	["illustrator:mou__ganning"] = "君桓文化",

  ["~mou__ganning"] = "蛮将休得猖狂！呃啊！",
}

General:new(extension, "mou__caopi", "wei", 3):addSkills { "mou__xingshang", "mou__fangzhu", "mou__songwei" }
Fk:loadTranslationTable{
  ["mou__caopi"] = "谋曹丕",
  ["#mou__caopi"] = "魏文帝",
  ["illustrator:mou__caopi"] = "铁杵",

  ["~mou__caopi"] = "大魏如何踏破吴蜀，就全看叡儿了……",
}

General:new(extension, "mou__handang", "wu", 4):addSkills { "mou__gongqi", "mou__jiefan" }
Fk:loadTranslationTable{
  ["mou__handang"] = "谋韩当",
  ["#mou__handang"] = "石城侯",
  ["illustrator:mou__handang"] = "铁杵",

  ["~mou__handang"] = "吾子难堪大用，主公勿以重任相托……",
}

General:new(extension, "mou__guojia", "wei", 3):addSkills { "mou__tiandu", "mou__yiji" }
Fk:loadTranslationTable{
  ["mou__guojia"] = "谋郭嘉",
  ["#mou__guojia"] = "奉己佐君",
  ["illustrator:mou__guojia"] = "铁杵",

  ["~mou__guojia"] = "蒙天所召，嘉先去矣，咳咳咳……",
}

General:new(extension, "mou__sunce", "wu", 4):addSkills { "mou__jiang", "mou__hunzi", "mou__zhiba" }
Fk:loadTranslationTable{
  ["mou__sunce"] = "谋孙策",
  ["#mou__sunce"] = "江东的小霸王",
  ["illustrator:mou__sunce"] = "黯荧岛",

  ["$mou__yingzi_mou__sunce1"] = "今与公瑾相约，共图天下霸业！",
  ["$mou__yingzi_mou__sunce2"] = "空言岂尽意，跨马战沙场！",
  ["$yinghun_mou__sunce1"] = "父亲英魂犹在，助我定乱平贼！",
  ["$yinghun_mou__sunce2"] = "扫尽门庭之寇，贼自畏我之威！",
  ["~mou__sunce"] = "大志未展，权弟当继……",
}

General:new(extension, "mou__xiaoqiao", "wu", 3, 3, General.Female):addSkills { "mou__tianxiang", "mou__hongyan" }
Fk:loadTranslationTable{
  ["mou__xiaoqiao"] = "谋小乔",
  ["#mou__xiaoqiao"] = "矫情之花",
  ["illustrator:mou__xiaoqiao"] = "君桓文化",

  ["~mou__xiaoqiao"] = "朱颜易改，初心永在……",
}

General:new(extension, "mou__liucheng", "qun", 3, 3, General.Female):addSkills { "lueying", "yingwu" }
Fk:loadTranslationTable{
  ["mou__liucheng"] = "谋刘赪",
  ["#mou__liucheng"] = "泣梧的湘女",
  ["illustrator:mou__liucheng"] = "匠人绘",

  ["~mou__liucheng"] = "此番寻药未果，怎医叙儿之疾……",
}

General:new(extension, "mou__yangwan", "qun", 3, 3, General.Female):addSkills { "mingxuan", "xianchou" }
Fk:loadTranslationTable{
  ["mou__yangwan"] = "谋杨婉",
  ["#mou__yangwan"] = "迷计惑心",
  ["illustrator:mou__yangwan"] = "alien",

  ["~mou__yangwan"] = "引狗入寨，悔恨交加……",
}

General:new(extension, "mou__xiahoushi", "shu", 3, 3, General.Female):addSkills { "mou__qiaoshi", "mou__yanyu" }
Fk:loadTranslationTable{
  ["mou__xiahoushi"] = "谋夏侯氏",
  ["#mou__xiahoushi"] = "燕语呢喃",
  ["cv:mou__xiahoushi"] = "水原",
  ["illustrator:mou__xiahoushi"] = "凡果",

  ["~mou__xiahoushi"] = "玄鸟不曾归，君亦不再来……",
}

General:new(extension, "mou__zhurong", "shu", 4, 4, General.Female):addSkills { "mou__juxiang", "mou__lieren" }
Fk:loadTranslationTable{
  ["mou__zhurong"] = "谋祝融",
  ["#mou__zhurong"] = "野性的女王",
  ["illustrator:mou__zhurong"] = "刘小狼Syaoran",

  ["~mou__zhurong"] = "大王……这诸葛亮果然厉害……",
}

General:new(extension, "mou__zhangfei", "shu", 4):addSkills { "mou__paoxiao", "mou__xieji" }
Fk:loadTranslationTable{
  ["mou__zhangfei"] = "谋张飞",
  ["#mou__zhangfei"] = "义付桃园",
  ["illustrator:mou__zhangfei"] = "凡果",

  ["~mou__zhangfei"] = "不恤士卒，终为小人所害！",
}

General:new(extension, "mou__zhaoyun", "shu", 4):addSkills { "mou__longdan", "mou__jizhu" }
Fk:loadTranslationTable{
  ["mou__zhaoyun"] = "谋赵云",
  ["#mou__zhaoyun"] = "七进七出",
  ["illustrator:mou__zhaoyun"] = "匠人绘",

  ["~mou__zhaoyun"] = "汉室未兴，功业未成……",
}

General:new(extension, "mou__xiahoudun", "wei", 4):addSkills { "mou__ganglie", "mou__qingjian" }
Fk:loadTranslationTable{
  ["mou__xiahoudun"] = "谋夏侯惇",
  ["#mou__xiahoudun"] = "独眼的罗刹",
  ["illustrator:mou__xiahoudun"] = "游卡",

  ["~mou__xiahoudun"] = "急功盲进，实是有愧丞相……",
}

General:new(extension, "mou__xiahouyuan", "wei", 4):addSkills { "mou__shensu", "zhengzi" }
Fk:loadTranslationTable{
  ["mou__xiahouyuan"] = "谋夏侯渊",
  ["#mou__xiahouyuan"] = "虎步关右",
  ["illustrator:mou__xiahouyuan"] = "铁杵",

  ["~mou__xiahouyuan"] = "若非中其奸计，吾岂会命丧贼手……",
}

General:new(extension, "mou__zhuran", "wu", 4):addSkills { "zhenweiz", "heyuan" }
Fk:loadTranslationTable{
  ["mou__zhuran"] = "谋朱然",
  ["#mou__zhuran"] = "不动之督",
  ["illustrator:mou__zhuran"] = "zoo",

  ["!mou__zhuran"] = "挫敌卫疆半载，吴名威震敌国！",
  ["~mou__zhuran"] = "粮尽杀马，马尽食革，但有死无降耳。",
}

General:new(extension, "mou__huanggai", "wu", 4):addSkills { "mou__kurou", "mou__zhaxiang" }
Fk:loadTranslationTable{
  ["mou__huanggai"] = "谋黄盖",
  ["#mou__huanggai"] = "轻身为国",
  ["illustrator:mou__huanggai"] = "错落宇宙",

  ["~mou__huanggai"] = "哈哈哈哈，公瑾计成，老夫死也无憾了……",
}

local caoren = General:new(extension, "mou__caoren", "wei", 4)
caoren.shield = 1
caoren:addSkills { "mou__jushou", "mou__jiewei" }
Fk:loadTranslationTable{
  ["mou__caoren"] = "谋曹仁",
  ["#mou__caoren"] = "固若金汤",
  ["illustrator:mou__caoren"] = "铁杵",

  ["~mou__caoren"] = "吾身可殉，然襄樊之地万不可落于吴蜀之手……",
}

General:new(extension, "mou__yujin", "wei", 4):addSkills { "mou__xiayuan", "mou__jieyue" }
Fk:loadTranslationTable{
  ["mou__yujin"] = "谋于禁",
  ["#mou__yujin"] = "威严毅重",
  ["illustrator:mou__yujin"] = "君桓文化",

  ["~mou__yujin"] = "禁……愧于丞相……",
}

General:new(extension, "mou__huangzhong", "shu", 4):addSkills { "mou__liegong" }
Fk:loadTranslationTable{
  ["mou__huangzhong"] = "谋黄忠",
  ["#mou__huangzhong"] = "没金铩羽",
  ["cv:mou__huangzhong"] = "金垚",
  ["illustrator:mou__huangzhong"] = "漫想族",

  ["~mou__huangzhong"] = "弦断弓藏，将老孤亡…",
}

General:new(extension, "mou__lvmeng", "wu", 4):addSkills { "mou__keji", "dujiang" }
Fk:loadTranslationTable{
  ["mou__lvmeng"] = "谋吕蒙",
  ["#mou__lvmeng"] = "苍江一笠",
  ["cv:mou__lvmeng"] = "刘强",
  ["illustrator:mou__lvmeng"] = "君桓文化",

  ["~mou__lvmeng"] = "义封胆略过人，主公可任之……",
}

General:new(extension, "mou__huangyueying", "shu", 3, 3, General.Female):addSkills { "mou__jizhi", "mou__qicai" }
Fk:loadTranslationTable{
  ["mou__huangyueying"] = "谋黄月英",
  ["#mou__huangyueying"] = "足智多谋",
  ["illustrator:mou__huangyueying"] = "黯荧岛",

  ["~mou__huangyueying"] = "何日北平中原，夫君再返隆中……",
}

General:new(extension, "mou__luzhi", "qun", 3):addSkills { "mou__mingren", "mou__zhenliang" }
Fk:loadTranslationTable{
  ["mou__luzhi"] = "谋卢植",
  ["#mou__luzhi"] = "国之桢干",
  ["cv:mou__luzhi"] = "袁国庆",
  ["illustrator:mou__luzhi"] = "君桓文化",

  ["~mou__luzhi"] = "历数有尽，天命有归……",
}

General:new(extension, "mou__luxun", "wu", 3):addSkills { "mou__qianxun", "mou__lianying" }
Fk:loadTranslationTable{
  ["mou__luxun"] = "谋陆逊",
  ["#mou__luxun"] = "儒生雄才",
  ["illustrator:mou__luxun"] = "凝聚永恒",

  ["~mou__luxun"] = "清玉岂容有污，今唯以死自证！",
}

General:new(extension, "mou__guohuai", "wei", 4):addSkills { "mou__jingce" }
Fk:loadTranslationTable{
  ["mou__guohuai"] = "谋郭淮",
  ["#mou__guohuai"] = "垂问秦雍",
  ["illustrator:mou__guohuai"] = "铁杵",

  ["!mou__guohuai"] = "哈哈哈哈，此功当与众将共享。",
  ["~mou__guohuai"] = "五子哀母，不惜其身，淮又安能坐视。",
}

General:new(extension, "mou__sunshangxiang", "shu", 4, 4, General.Female):addSkills { "mou__jieyin", "mou__liangzhu", "mou__xiaoji" }
Fk:loadTranslationTable{
  ["mou__sunshangxiang"] = "谋孙尚香",
  ["#mou__sunshangxiang"] = "骄豪明俏",
  ["illustrator:mou__sunshangxiang"] = "暗金",

  ["~mou__sunshangxiang"] = "此去一别，竟无再见之日……",
}

General:new(extension, "mou__yuanshao", "qun", 4):addSkills { "mou__luanji", "mou__xueyi" }
Fk:loadTranslationTable{
  ["mou__yuanshao"] = "谋袁绍",
  ["#mou__yuanshao"] = "高贵的名门",
  ["illustrator:mou__yuanshao"] = "铁杵",

  ["~mou__yuanshao"] = "我不可能输给曹阿瞒，不可能！",
}

local huaxiong = General:new(extension, "mou__huaxiong", "qun", 3, 4)
huaxiong.shield = 1
huaxiong:addSkills { "mou__yaowu", "mou__yangwei" }
Fk:loadTranslationTable{
  ["mou__huaxiong"] = "谋华雄",
  ["#mou__huaxiong"] = "跋扈雄狮",
  ["illustrator:mou__huaxiong"] = "三道纹",

  ["~mou__huaxiong"] = "小小马弓手，竟然……啊……",
}

General:new(extension, "mou__menghuo", "shu", 4):addSkills { "mou__huoshou", "mou__zaiqi" }
Fk:loadTranslationTable{
  ["mou__menghuo"] = "谋孟获",
  ["#mou__menghuo"] = "南蛮王",
  ["illustrator:mou__menghuo"] = "刘小狼Syaoran",

  ["~mou__menghuo"] = "吾等谨遵丞相教诲，永不复叛……",
}

local jiangwei = General:new(extension, "mou__jiangwei", "shu", 4)
jiangwei.shield = 1
jiangwei:addSkills { "mou__tiaoxin", "mou__zhiji" }
Fk:loadTranslationTable{
  ["mou__jiangwei"] = "谋姜维",
  ["#mou__jiangwei"] = "见危授命",
  ["cv:mou__jiangwei"] = "杨超然",
  ["illustrator:mou__jiangwei"] = "君桓文化",

  ["~mou__jiangwei"] = "市井鱼龙易一统，护国麒麟难擎天……",
}

General:new(extension, "mou__guanyu", "shu", 4):addSkills { "mou__wusheng", "mou__yijue" }
Fk:loadTranslationTable{
  ["mou__guanyu"] = "谋关羽",
  ["#mou__guanyu"] = "关圣帝君",
  ["illustrator:mou__guanyu"] = "错落宇宙",

  ["~mou__guanyu"] = "大哥，翼德，来生再于桃园，论豪情壮志……",
}

General:new(extension, "mou__gaoshun", "qun", 4):addSkills { "mou__xianzhen", "mou__jinjiu" }
Fk:loadTranslationTable{
  ["mou__gaoshun"] = "谋高顺",
  ["#mou__gaoshun"] = "攻无不克",
  ["illustrator:mou__gaoshun"] = "铁杵",

  ["~mou__gaoshun"] = "宁为断头鬼，不当受降虏……",
}

General:new(extension, "mou__gongsunzan", "qun", 4):addSkills { "mou__yicong", "mou__qiaomeng" }
Fk:loadTranslationTable{
  ["mou__gongsunzan"] = "谋公孙瓒",
  ["#mou__gongsunzan"] = "劲震幽土",
  ["illustrator:mou__gongsunzan"] = "铁杵",

  ["~mou__gongsunzan"] = "称雄半生，岂可为他人俘虏，啊啊啊……",
}

General:new(extension, "mou__zhugejin", "wu", 3):addSkills { "mou__huanshi", "mou__hongyuan", "mou__mingzhe" }
Fk:loadTranslationTable{
  ["mou__zhugejin"] = "谋诸葛瑾",
  ["#mou__zhugejin"] = "才猷蕴借",
  ["illustrator:mou__zhugejin"] = "铁杵",

  ["~mou__zhugejin"] = "君臣相托，生死不渝……",
}

General:new(extension, "mou__zhangliao", "wei", 4):addSkills { "mou__tuxi", "mou__dengfeng" }
Fk:loadTranslationTable{
  ["mou__zhangliao"] = "谋张辽",
  ["#mou__zhangliao"] = "古之召虎",
  ["illustrator:mou__zhangliao"] = "MUMU",

  ["~mou__zhangliao"] = "陛下亲临问疾，臣诚惶诚恐……",
}

General:new(extension, "mou__lvbu", "qun", 5):addSkills { "mou__wushuang", "mou__liyu" }
Fk:loadTranslationTable{
  ["mou__lvbu"] = "谋吕布",
  ["#mou__lvbu"] = "宇内无双",
  ["illustrator:mou__lvbu"] = "凝聚永恒",

  ["~mou__lvbu"] = "布为阶下囚，兄为殿上客，何不一言相救？",
  ["!mou__lvbu"] = "哈哈哈哈，貂蝉、天下皆我所有。",
}

General:new(extension, "mou__chentai", "wei", 4):addSkills { "dengxian", "zhejian" }
Fk:loadTranslationTable{
  ["mou__chentai"] = "谋陈泰",
  --["#mou__chentai"] = "",

  ["~mou__chentai"] = "",
}

return extension
