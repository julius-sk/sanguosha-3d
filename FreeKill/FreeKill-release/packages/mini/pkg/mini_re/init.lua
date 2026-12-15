local extension = Package("mini_re")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_re/skills")

Fk:loadTranslationTable{
  ["mini_re"] = "小程序-万象",
  ["mini_sp"] = "小程序SP",
  ["mini_star"] = "小程序星",
  ["mini_mou"] = "小程序谋",
}

General:new(extension, "mini__yangxiu", "wei", 3):addSkills { "mini__danlao", "mini__jilei" }
Fk:loadTranslationTable{
  ["mini__yangxiu"] = "杨修",
  ["#mini__yangxiu"] = "恃才放旷",
  ["illustrator:mini__yangxiu"] = "NOVART",

  ["~mini__yangxiu"] = "哎！吾是聪明反被聪明误啊！",
}

General:new(extension, "mini_sp__pangde", "wei", 4):addSkills { "mini__juesi", "mashu" }
Fk:loadTranslationTable{
  ["mini_sp__pangde"] = "庞德",
  ["#mini_sp__pangde"] = "抬榇之悟",
  ["illustrator:mini_sp__pangde"] = "铁杵文化",

  ["~mini_sp__pangde"] = "要杀便杀，吾誓不降贼。",
}

General:new(extension, "mini_sp__caiwenji", "wei", 3, 3, General.Female):addSkills { "chenqing", "mini__mozhi" }
Fk:loadTranslationTable{
  ["mini_sp__caiwenji"] = "蔡文姬",
  ["#mini_sp__caiwenji"] = "金璧之才",
  ["illustrator:mini_sp__caiwenji"] = "town",

  ["$chenqing_mini_sp__caiwenji1"] = "虎士成林，何惜疾足一骑。",
  ["$chenqing_mini_sp__caiwenji2"] = "翩翩吹我衣，肃肃入我耳。",
  ["~mini_sp__caiwenji"] = "今生悲苦，总算完结了。",
}

General:new(extension, "mini_sp__machao", "qun", 4):addSkills { "mini__zhuiji", "mini__shichou" }
Fk:loadTranslationTable{
  ["mini_sp__machao"] = "马超",
  ["#mini_sp__machao"] = "西凉的猛狮",
  ["illustrator:mini_sp__machao"] = "聚一_空间波",

  ["~mini_sp__machao"] = "未能尽诛仇敌，我不甘心！",
}

General:new(extension, "mini__guanyinping", "shu", 3, 3, General.Female):addSkills { "mini__xuehen", "mini__huxiao", "mini__wuji" }
Fk:loadTranslationTable{
  ["mini__guanyinping"] = "关银屏",
  ["#mini__guanyinping"] = "烈焰炽魂",

  ["~mini__guanyinping"] = "女儿无能，竟使父亲蒙羞……",
}

General:new(extension, "mini__xiahouba", "shu", 4):addSkills { "mini__baobian" }
Fk:loadTranslationTable{
  ["mini__xiahouba"] = "夏侯霸",
  ["#mini__xiahouba"] = "棘途壮志",
  ["illustrator:mini__xiahouba"] = "枭瞳",

  ["$m_ex__tiaoxin_mini__xiahouba1"] = "汝等久食魏禄，今怎可助贼篡国！",
  ["$m_ex__tiaoxin_mini__xiahouba2"] = "寡谋少勇之辈，速速回阵，可免一死！",
  ["$os_ex__paoxiao_mini__xiahouba1"] = "此等土鸡瓦犬之辈，安为我一合之将！",
  ["$os_ex__paoxiao_mini__xiahouba2"] = "既为先锋，合当斩将刈旗！",
  ["$mini__shensu_mini__xiahouba1"] = "时时快敌一步，方可盈握先机。",
  ["$mini__shensu_mini__xiahouba2"] = "兵力悬殊，那就速袭决胜。",
  ["~mini__xiahouba"] = "可怜半生骁勇将，一朝毙命流矢下……",
}

General:new(extension, "mini__xingcai", "shu", 3, 3, General.Female):addSkills { "mini__shenxian", "mini__qiangwu" }
Fk:loadTranslationTable{
  ["mini__xingcai"] = "张星彩",
  ["#mini__xingcai"] = "敬哀皇后",

  ["~mini__xingcai"] = "汉室一统，终成黄粱……",
}

General:new(extension, "mini__zumao", "wu", 4):addSkills { "mini__yinbing", "juedi" }
Fk:loadTranslationTable{
  ["mini__zumao"] = "祖茂",
  ["#mini__zumao"] = "碧血染赤帻",
  ["illustrator:mini__zumao"] = "聚一_空间波",

  ["$juedi_mini__zumao1"] = "我们都别想活着离开！",
  ["$juedi_mini__zumao2"] = "胜利！或者死！",
  ["~mini__zumao"] = "这一次……是走不脱了……",
}

General:new(extension, "mini__sunluyu", "wu", 3, 3, General.Female):addSkills { "mini__meibu", "mini__mumu" }
Fk:loadTranslationTable{
  ["mini__sunluyu"] = "孙鲁育",
  ["#mini__sunluyu"] = "舍身饲虎",
  ["cv:mini__sunluyu"] = "洛天依",

  ["!mini__sunluyu"] = "一举赢得大胜，此处应有掌声。",
  ["~mini__sunluyu"] = "苔花虽小亦妍开，暗角何待春风来。",
}

General:new(extension, "mini_sp__jiangwei", "wei", 4):addSkills { "mini__kunfen", "mini__fengliang" }
Fk:loadTranslationTable{
  ["mini_sp__jiangwei"] = "姜维",
  ["#mini_sp__jiangwei"] = "幼麒",
  ["illustrator:mini_sp__jiangwei"] = "depp",

  ["$m_ex__tiaoxin_mini_sp__jiangwei1"] = "让你三招还不敢跟我打吗？",
  ["$m_ex__tiaoxin_mini_sp__jiangwei2"] = "你既不敢动手，只能爷爷我动嘴了。",
  ["~mini_sp__jiangwei"] = "呃唉，为何没有早遇丞相……",
}

General:new(extension, "mini_sp__huangyueying", "qun", 3, 3, General.Female):addSkills { "ol__jiqiao", "mini__linglong", "qicai" }
Fk:loadTranslationTable{
  ["mini_sp__huangyueying"] = "黄月英",
  ["#mini_sp__huangyueying"] = "闺中璞玉",
  ["illustrator:mini_sp__huangyueying"] = "zoo",

  ["$ol__jiqiao_mini_sp__huangyueying1"] = "此物甚是精妙，待吾一探究竟！",
  ["$ol__jiqiao_mini_sp__huangyueying2"] = "拆机补器，自明其中奥妙！",
  ["~mini_sp__huangyueying"] = "隆中……安否……",
}

General:new(extension, "mini__guansuo", "shu", 4):addSkills { "mini__zhengnan", "xiefang" }
Fk:loadTranslationTable{
  ["mini__guansuo"] = "关索",
  ["#mini__guansuo"] = "倜傥孑侠",
  ["illustrator:mini__guansuo"] = "第七个桔子",

  ["$ex__wusheng_mini__guansuo"] = "凝霜灿雪偃月刀，鲜衣怒马少年郎。",
  ["$m_ex__dangxian_mini__guansuo"] = "新婚燕尔，自当快去快回！",
  ["$ty_ex__zhiman_mini__guansuo"] = "良辰吉日，岂能徒增刀兵？",
  ["~mini__guansuo"] = "连枝共冢作新房，阴司同觅平阳巷。",
}

General:new(extension, "mini__baosanniang", "shu", 3, 3, General.Female):addSkills { "mini__wuniang", "mini__xushen", "mini__zhennan" }
Fk:loadTranslationTable{
  ["mini__baosanniang"] = "鲍三娘",
  ["#mini__baosanniang"] = "平南之巾帼",
  ["illustrator:mini__baosanniang"] = "第七个桔子",

  ["~mini__baosanniang"] = "合卺并饮断魂酒，来世再续龙凤钗。",
}

General:new(extension, "mini__zhugeguo", "shu", 3, 3, General.Female):addSkills { "mini__qirang", "yuhua" }
Fk:loadTranslationTable{
  ["mini__zhugeguo"] = "诸葛果",
  ["#mini__zhugeguo"] = "凤阁乘烟",

  ["$yuhua_mini__zhugeguo1"] = "登天信有基，升仙岂无术。",
  ["$yuhua_mini__zhugeguo2"] = "孽飞烟，镇长河。",
  ["~mini__zhugeguo"] = "天劫难渡，魂入归墟……",
}

General:new(extension, "mini__caochun", "wei", 4):addSkills { "mini__shanjia" }
Fk:loadTranslationTable{
  ["mini__caochun"] = "曹纯",
  ["#mini__caochun"] = "虎豹骑首",
  --["illustrator:mini__caochun"] = "",

  ["~mini__caochun"] = "正当壮年，奈何武志未展……",
}

General:new(extension, "mini__litong", "wei", 4):addSkills { "mini__tuifeng" }
Fk:loadTranslationTable{
  ["mini__litong"] = "李通",
  ["#mini__litong"] = "万亿吾独往",
  ["illustrator:mini__litong"] = "彭宇",

  ["~mini__litong"] = "马超小儿！",
}

General:new(extension, "mini__liuqi", "qun", 3):addSkills { "mini__wenji", "mini__tunjiang" }
Fk:loadTranslationTable{
  ["mini__liuqi"] = "刘琦",
  ["#mini__liuqi"] = "居外而安",
  ["illustrator:mini__liuqi"] = "汇聚艺堂",

  ["~mini__liuqi"] = "荆州，回不去了吗？",
}

General:new(extension, "sunhanhua", "wu", 3, 3, General.Female):addSkills { "mini__chongxu", "miaojian", "lianhuas" }
Fk:loadTranslationTable{
  ["sunhanhua"] = "孙寒华",
  ["#sunhanhua"] = "挣绽的青莲",
  ["illustrator:sunhanhua"] = "匠人绘",

  ["!sunhanhua"] = "神归则心通而性逸，形坚则气固而命全。",
  ["~sunhanhua"] = "天有寒暑，人有死生……",
}

General:new(extension, "mini__wangyuanji", "wei", 3, 3, General.Female):addSkills { "mini__qianchong", "shangjian" }
Fk:loadTranslationTable{
  ["mini__wangyuanji"] = "王元姬",
  ["#mini__wangyuanji"] = "蝶影翩跹",
  --["illustrator:mini__wangyuanji"] = "",

  ["~mini__wangyuanji"] = "桃符性急，汝为兄不慈，恐必不能相容……",
}

General:new(extension, "mini__simashi", "wei", 4):addSkills { "mini__jinglve", "mini__baiyi" }
Fk:loadTranslationTable{
  ["mini__simashi"] = "司马师",
  ["#mini__simashi"] = "摧坚荡异",
  ["illustrator:mini__simashi"] = "随随",

  ["~mini__simashi"] = "清商渐起，司马氏天数亦尽於……",
}

General:new(extension, "mini_sp__taishici", "qun", 4):addSkills { "mini__jixu" }
Fk:loadTranslationTable{
  ["mini_sp__taishici"] = "太史慈",
  ["#mini_sp__taishici"] = "北海酬恩",
  ["illustrator:mini_sp__taishici"] = "邹锋",

  ["~mini_sp__taishici"] = "文举之恩，子义已报。",
}

General:new(extension, "mini__liuyao", "qun", 4):addSkills { "mini__kannan" }
Fk:loadTranslationTable{
  ["mini__liuyao"] = "刘繇",
  ["#mini__liuyao"] = "宗英外镇",
  ["illustrator:mini__liuyao"] = "妙喵",

  ["~mini__liuyao"] = "四海烽起，无有存身之地……",
}

General:new(extension, "mini__shamoke", "shu", 4):addSkills { "jilis", "yingong" }
Fk:loadTranslationTable{
  ["mini__shamoke"] = "沙摩柯",
  ["#mini__shamoke"] = "五溪蛮王",
  ["illustrator:mini__shamoke"] = "黯荧岛",

  ["$jilis_mini__shamoke1"] = "吾喜奇兵异器，尤善使精铁蒺藜！",
  ["$jilis_mini__shamoke2"] = "蒺藜已出，还不乖乖交出命来！",
  ["~mini__shamoke"] = "火势太大，快撤！啊——",
}

General:new(extension, "mini__wangcan", "wei", 3):addSkills { "mini__qiai", "mini__shanxiw" }
Fk:loadTranslationTable{
  ["mini__wangcan"] = "王粲",
  ["#mini__wangcan"] = "词章纵横",
  ["illustrator:mini__wangcan"] = "极智",

  ["~mini__wangcan"] = "即戎有授命，兹理不可违。",
}

General:new(extension, "mini__bianfuren", "wei", 3, 3, General.Female):addSkills { "mini__wanwei", "mini__yuejian" }
Fk:loadTranslationTable{
  ["mini__bianfuren"] = "卞夫人",
  ["#mini__bianfuren"] = "紫绡雪颜",
  ["illustrator:mini__bianfuren"] = "凡果",
}

General:new(extension, "mini__mifuren", "shu", 3, 3, General.Female):addSkills { "mobile__guixiu", "mini__qingyu", "mini__xuancun" }
Fk:loadTranslationTable{
  ["mini__mifuren"] = "糜夫人",
  ["#mini__mifuren"] = "乱世沉香",

  ["$mobile__guixiu_mini__mifuren1"] = "坐秀闺中，亦明正理。",
  ["$mobile__guixiu_mini__mifuren2"] = "夜依闺楼月，复影自相怜。",
  ["~mini__mifuren"] = "子龙将军，请保重……",
}

General:new(extension, "mini__caizhenji", "wei", 3, 3, General.Female):addSkills { "mini__sheyi", "mini__tianyin" }
Fk:loadTranslationTable{
  ["mini__caizhenji"] = "蔡贞姬",
  ["#mini__caizhenji"] = "舍心顾复",
  ["illustrator:mini__caizhenji"] = "匠人绘",

  ["~mini__caizhenji"] = "吾狠心舍裔，却也难堪骨肉分离……",
}

General:new(extension, "mini__zhangchangpu", "wei", 3, 3, General.Female):addSkills { "mini__difei", "mini__yanjiao" }
Fk:loadTranslationTable{
  ["mini__zhangchangpu"] = "张昌蒲",
  ["#mini__zhangchangpu"] = "厉色严教",
  ["illustrator:mini__zhangchangpu"] = "福州暗金",

  ["~mini__zhangchangpu"] = "你我同为妾室，为何迫我至此……",
}

General:new(extension, "mini_star__ganning", "qun", 4):addSkills { "mini__jinfan", "mini__sheque" }
Fk:loadTranslationTable{
  ["mini_star__ganning"] = "星甘宁",
  ["#mini_star__ganning"] = "铃震没羽",
  --["illustrator:mini_star__ganning"] = "",

  ["~mini_star__ganning"] = "公绩……悔不该射那一箭……",
}

General:new(extension, "mini_star__weiyan", "qun", 4):addSkills { "mini__guli", "mini__aosi" }
Fk:loadTranslationTable{
  ["mini_star__weiyan"] = "星魏延",
  ["#mini_star__weiyan"] = "骜勇孤战",
  ["illustrator:mini_star__weiyan"] = "", -- 啖彘吮血

  ["~mini_star__weiyan"] = "虽无狼子野心，还是难被恩纳啊……",
}

General:new(extension, "mini_star__huangzhong", "qun", 4):addSkills { "mini__shidi", "mini__yishi", "mini__qishe" }
Fk:loadTranslationTable{
  ["mini_star__huangzhong"] = "星黄忠",
  ["#mini_star__huangzhong"] = "强挚烈弓",
  ["illustrator:mini_star__huangzhong"] = "凡果", -- 踏浪弯弓

  ["~mini_star__huangzhong"] = "太守！黄忠无罪！",
}

General:new(extension, "mini_mou__sunquan", "wu", 4):addSkills { "mini_mou__zhiheng", "mini_mou__tongye" }
Fk:loadTranslationTable{
  ["mini_mou__sunquan"] = "谋孙权",
  ["#mini_mou__sunquan"] = "江东大帝",
  ["illustrator:mini_mou__sunquan"] = "枭瞳",

  ["~mini_mou__sunquan"] = "传朕口谕，急诏元逊……",
}

General:new(extension, "mini_mou__gaoshun", "qun", 4):addSkills { "mini_mou__xianzhen", "mou__jinjiu" }
Fk:loadTranslationTable{
  ["mini_mou__gaoshun"] = "谋高顺",
  ["#mini_mou__gaoshun"] = "攻无不克",
  ["illustrator:mini_mou__gaoshun"] = "SY",

  ["$mou__jinjiu_mini_mou__gaoshun1"] = "入我营者，纵酒必诛！",
  ["$mou__jinjiu_mini_mou__gaoshun2"] = "军令在前，违者当斩！",
  ["!mini_mou__gaoshun"] = "逢战必胜，可谓天下雄师！",
  ["~mini_mou__gaoshun"] = "顺知必败而不得谏，故不发一言……",
}

--General:new(extension, "mini_mou__huanggai", "wu", 4):addSkills { "mini_mou__kurou", "mou__zhaxiang" }
Fk:loadTranslationTable{
  ["mini_mou__huanggai"] = "谋黄盖",
  ["#mini_mou__huanggai"] = "轻身为国",
  ["illustrator:mini_mou__huanggai"] = "瞌瞌一休",

  ["$mou__zhaxiang_mini_mou__huanggai1"] = "兵不厌诈，自古有云啊。",
  ["$mou__zhaxiang_mini_mou__huanggai2"] = "身入敌营，方可一战，定乾坤！",
  ["~mini_mou__huanggai"] = "公瑾……保护好我们的……江东……",
}

General:new(extension, "mini_mou__huangyueying", "shu", 3, 3, General.Female):addSkills { "mini_mou__jizhi", "mini_mou__qicai" }
Fk:loadTranslationTable{
  ["mini_mou__huangyueying"] = "谋黄月英",
  ["#mini_mou__huangyueying"] = "足智多谋",

  ["~mini_mou__huangyueying"] = "愿隆中归隐，不复奢望……",
}

General:new(extension, "mini_mou__diaochan", "qun", 3, 3, General.Female):addSkills { "mini_mou__lijian", "mini_mou__biyue" }
Fk:loadTranslationTable{
  ["mini_mou__diaochan"] = "谋貂蝉",
  ["#mini_mou__diaochan"] = "离间计",

  ["~mini_mou__diaochan"] = "尽负国事，难念真情……",
}

local huaxiong = General:new(extension, "mini_mou__huaxiong", "qun", 4)
huaxiong.shield = 1
huaxiong:addSkills { "mini_mou__yaowu", "mou__yangwei" }
Fk:loadTranslationTable{
  ["mini_mou__huaxiong"] = "谋华雄",
  ["#mini_mou__huaxiong"] = "跋扈雄狮",
  ["illustrator:mini_mou__huaxiong"] = "铁杵文化", -- 胆气绝伦

  ["$mou__yangwei_mini_mou__huaxiong1"] = "没人敢上了吗？嗯？",
  ["$mou__yangwei_mini_mou__huaxiong2"] = "只有我，才是天下无敌！",
  ["~mini_mou__huaxiong"] = "呃啊，红脸小儿……唔……",
}

General:new(extension, "mini_mou__guojia", "wei", 3):addSkills { "mini_mou__tiandu", "mini_mou__yiji" }
Fk:loadTranslationTable{
  ["mini_mou__guojia"] = "谋郭嘉",
  ["#mini_mou__guojia"] = "奉己佐君",
  ["illustrator:mini_mou__guojia"] = "铁杵",

  ["~mini_mou__guojia"] = "蒙天所召，嘉先去矣，咳咳咳……",
}

General:new(extension, "mini_mou__handang", "wu", 4):addSkills { "mini_mou__gongqi", "mini_mou__jiefan" }
Fk:loadTranslationTable{
  ["mini_mou__handang"] = "谋韩当",
  ["#mini_mou__handang"] = "石城侯",
  ["illustrator:mini_mou__handang"] = "鬼画府",

  ["~mini_mou__handang"] = "不能再讨叛乱，卫国之安了……",
}

General:new(extension, "mini_mou__sunshangxiang", "shu", 4, 4, General.Female):addSkills { "mini_mou__liangzhu", "mini_mou__jieyin" }
Fk:loadTranslationTable{
  ["mini_mou__sunshangxiang"] = "谋孙尚香",
  ["#mini_mou__sunshangxiang"] = "骄豪明俏",

  ["~mini_mou__sunshangxiang"] = "妾身，绝不独活……",
}

General:new(extension, "mini_mou__zhangliao", "wei", 4):addSkills { "mini_mou__tuxi", "mou__dengfeng" }
Fk:loadTranslationTable{
  ["mini_mou__zhangliao"] = "谋张辽",
  ["#mini_mou__zhangliao"] = "骁军夜袭",

  ["$mou__dengfeng_mini_mou__zhangliao1"] = "尔等之围，吾视若无物！",
  ["$mou__dengfeng_mini_mou__zhangliao2"] = "力挫甘宁凌统，直取孙权首级！",
  ["~mini_mou__zhangliao"] = "骨埋大魏土，魂壮逍遥津！",
}

General:new(extension, "mini_mou__liucheng", "qun", 3, 3, General.Female):addSkills { "mini_mou__lueying", "mini_mou__yingwu" }
Fk:loadTranslationTable{
  ["mini_mou__liucheng"] = "谋刘赪",
  ["#mini_mou__liucheng"] = "泣梧的湘女",
  ["illustrator:mini_mou__liucheng"] = "鱼仔",

  ["~mini_mou__liucheng"] = "武力再强，亦难救叙儿……",
}

General:new(extension, "mini_mou__zhaoyun", "shu", 4):addSkills { "mini_mou__longdan", "mini_mou__jizhu" }
Fk:loadTranslationTable{
  ["mini_mou__zhaoyun"] = "谋赵云",
  ["#mini_mou__zhaoyun"] = "七进七出",
  ["illustrator:mini_mou__zhaoyun"] = "DH",

  ["~mini_mou__zhaoyun"] = "伐逆寇，兴汉室，吾难忘之……",
}

General:new(extension, "mini_mou__xiahouyuan", "wei", 4):addSkills { "mini_mou__shensu", "zhengzi" }
Fk:loadTranslationTable{
  ["mini_mou__xiahouyuan"] = "谋夏侯渊",
  ["#mini_mou__xiahouyuan"] = "虎步关右",
  ["illustrator:mini_mou__xiahouyuan"] = "小牛", -- 神速破敌

  ["~mini_mou__xiahouyuan"] = "",
}

General:new(extension, "mini_mou__lvbu", "qun", 5):addSkills { "mini_mou__wushuang", "mini_mou__liyu" }
Fk:loadTranslationTable{
  ["mini_mou__lvbu"] = "谋吕布",
  ["#mini_mou__lvbu"] = "宇内无双",
  ["illustrator:mini_mou__lvbu"] = "三眼皮猴的万宝路", -- 马年限定

  ["!mini_mou__lvbu"] = "大好天下，皆为我驰骋之处！",
  ["~mini_mou__lvbu"] = "终为人所缚，再无行千里之力……",
}

General:new(extension, "mini_mou__zhenji", "wei", 3, 3, General.Female):addSkills { "mini_mou__luoshen", "mini_mou__qingguo" }
Fk:loadTranslationTable{
  ["mini_mou__zhenji"] = "谋甄姬",
  ["#mini_mou__zhenji"] = "薄幸幽兰",
  ["illustrator:mini_mou__zhenji"] = "匠人绘",

  ["~mini_mou__zhenji"] = "你我旧情既断，卿自可弃我于广寒。",
}

General:new(extension, "mini_mou__zhouyu", "wu", 3):addSkills { "mini_mou__yingzi", "mini_mou__fanjian" }
Fk:loadTranslationTable{
  ["mini_mou__zhouyu"] = "谋周瑜",
  ["#mini_mou__zhouyu"] = "江淮之杰",
  --["illustrator:mini_mou__zhouyu"] = "",

  ["~mini_mou__zhouyu"] = "",
}

General:new(extension, "mini_mou__menghuo", "shu", 4):addSkills { "mini_mou__huoshou", "mini_mou__zaiqi" }
Fk:loadTranslationTable{
  ["mini_mou__menghuo"] = "谋孟获",
  ["#mini_mou__menghuo"] = "南蛮王",
  ["illustrator:mini_mou__menghuo"] = "", -- 蛮疆同征

  ["~mini_mou__menghuo"] = "花已落，我再也护不住你了。",
}

General:new(extension, "mini_mou__zhurong", "shu", 4, 4, General.Female):addSkills { "mou__juxiang", "mini_mou__lieren" }
Fk:loadTranslationTable{
  ["mini_mou__zhurong"] = "谋祝融",
  ["#mini_mou__zhurong"] = "野性的女王",
  ["illustrator:mini_mou__zhurong"] = "",

  ["~mini_mou__zhurong"] = "不能再陪你冲锋了。",
}

General:new(extension, "mini_mou__zhangfei", "shu", 4):addSkills { "mini_mou__paoxiao", "mini_mou__xieji" }
Fk:loadTranslationTable{
  ["mini_mou__zhangfei"] = "谋张飞",
  ["#mini_mou__zhangfei"] = "义付桃园",
  ["illustrator:mini_mou__zhangfei"] = "黯荧岛", -- 豪宴千樽

  ["~mini_mou__zhangfei"] = "二哥，飞尽力了……",
}

General:new(extension, "mini_mou__wolong", "shu", 3):addSkills { "mini_mou__huoji", "mini_mou__kanpo" }
Fk:loadTranslationTable{
  ["mini_mou__wolong"] = "谋卧龙诸葛亮",
  ["#mini_mou__wolong"] = "忠武侯",
  ["illustrator:mini_mou__wolong"] = "鬼画府", -- 火烧博望 有火计失败分支配音

  ["~mini_mou__wolong"] = "亮……定展开济之志，报君三顾之恩……",
}

local mouZhugeliang = General:new(extension, "mini_mou__zhugeliang", "shu", 3)
mouZhugeliang.hidden = true
mouZhugeliang:addSkills { "mini_mou__guanxing", "mini_mou__kongcheng" }
Fk:loadTranslationTable{
  ["mini_mou__zhugeliang"] = "谋诸葛亮",
  ["#mini_mou__zhugeliang"] = "忠武侯",
  ["illustrator:mini_mou__zhugeliang"] = "沉睡千年", -- 胸怀千军

  ["~mini_mou__zhugeliang"] = "悠悠苍天，何薄于我……",
}

General:new(extension, "mini_mou__huangzhong", "shu", 4):addSkills { "mini_mou__liegong" }
Fk:loadTranslationTable{
  ["mini_mou__huangzhong"] = "谋黄忠",
  ["#mini_mou__huangzhong"] = "没金铩羽",
  ["illustrator:mini_mou__huangzhong"] = "石琨", -- 定军扬威

  ["~mini_mou__huangzhong"] = "不能为主公，破敌了……",
}

General:new(extension, "mini_mou__xiaoqiao", "wu", 3, 3, General.Female):addSkills { "mini_mou__tianxiang", "mou__hongyan" }
Fk:loadTranslationTable{
  ["mini_mou__xiaoqiao"] = "谋小乔",
  ["#mini_mou__xiaoqiao"] = "矫情之花",
  --["illustrator:mini_mou__xiaoqiao"] = "",

  ["~mini_mou__xiaoqiao"] = "",
}

General:new(extension, "mini_mou__lvmeng", "wu", 4):addSkills { "mini_mou__keji", "duojing" }
Fk:loadTranslationTable{
  ["mini_mou__lvmeng"] = "谋吕蒙",
  ["#mini_mou__lvmeng"] = "白衣渡江",
  -- ["illustrator:mini_mou__lvmeng"] = "",

  ["~mini_mou__lvmeng"] = "",
}

return extension
