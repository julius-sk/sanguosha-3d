local extension = Package:new("ofl_rare")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/zhencang/skills")

Fk:loadTranslationTable{
  ["ofl_rare"] = "线下-珍藏",
  ["fhyx"] = "飞鸿映雪",
  ["fhyx_ex"] = "飞鸿映雪",
  ["ofl_shiji"] = "飞鸿映雪",
  ["jiuding"] = "九鼎",
  ["qshm"] = "青史翰墨",
  ["cqym"] = "春秋演墨",
}

General:new(extension, "fhyx_ex__zhoutai", "wu", 4):addSkills { "fhyx_ex__buqu", "fhyx_ex__fenji" }
Fk:loadTranslationTable{
  ["fhyx_ex__zhoutai"] = "界周泰",
  ["#fhyx_ex__zhoutai"] = "历战之躯",
  ["illustrator:fhyx_ex__zhoutai"] = "梦想君",
}

General:new(extension, "fhyx_ex__yanliangwenchou", "qun", 4):addSkills { "fhyx_ex__shuangxiong", "fhyx_ex__xiayong" }
Fk:loadTranslationTable{
  ["fhyx_ex__yanliangwenchou"] = "界颜良文丑",
  ["#fhyx_ex__yanliangwenchou"] = "虎狼兄弟",
  ["illustrator:fhyx_ex__yanliangwenchou"] = "鬼画府",
}

General:new(extension, "fhyx__guanqiujian", "wei", 4):addSkills { "fhyx__zhengrong", "fhyx__hongju" }
Fk:loadTranslationTable{
  ["fhyx__guanqiujian"] = "毌丘俭",
  ["#fhyx__guanqiujian"] = "镌功铭征荣",
  ["illustrator:fhyx__guanqiujian"] = "鬼画府",

  ["~fhyx__guanqiujian"] = "空有鸿鹄之志……",
}

General:new(extension, "fhyx__liyans", "shu", 3):addSkills { "fhyx__duliang", "fhyx__fulin" }
Fk:loadTranslationTable{
  ["fhyx__liyans"] = "李严",
  ["#fhyx__liyans"] = "矜风流务",
  ["illustrator:fhyx__liyans"] = "梦回唐朝",

  ["~fhyx__liyans"] = "老臣，有愧圣恩……",
}

General:new(extension, "fhyx__caojie", "qun", 3, 3, General.Female):addSkills { "fhyx__shouxi", "fhyx__huimin" }
Fk:loadTranslationTable{
  ["fhyx__caojie"] = "曹节",
  ["#fhyx__caojie"] = "悬壶济世",
  ["illustrator:fhyx__caojie"] = "匠人绘·空山",

  ["~fhyx__caojie"] = "未能守护汉祚，实在遗憾……",
}

General:new(extension, "fhyx_ex__caiyong", "qun", 3):addSkills { "pizhuan", "fhyx__tongbo" }
Fk:loadTranslationTable{
  ["fhyx_ex__caiyong"] = "界蔡邕",
  ["#fhyx_ex__caiyong"] = "大鸿儒",
  ["illustrator:fhyx_ex__caiyong"] = "凝聚永恒",
}

General:new(extension, "ofl_shiji__bianfuren", "wei", 3, 3, General.Female):addSkills { "ofl_shiji__fuding", "ofl_shiji__yuejian" }
Fk:loadTranslationTable{
  ["ofl_shiji__bianfuren"] = "卞夫人",
  ["#ofl_shiji__bianfuren"] = "内助贤后",
  ["illustrator:ofl_shiji__bianfuren"] = "云涯",

  ["~ofl_shiji__bianfuren"] = "后职内事，君听外政，方是正道。",
}

General:new(extension, "ofl_shiji__chenzhen", "shu", 3):addSkills { "ofl_shiji__shameng" }
Fk:loadTranslationTable{
  ["ofl_shiji__chenzhen"] = "陈震",
  ["#ofl_shiji__chenzhen"] = "歃盟使节",
  ["illustrator:ofl_shiji__chenzhen"] = "君桓文化",
}

General:new(extension, "ofl_shiji__luotong", "wu", 4):addSkills { "ofl_shiji__minshi", "ofl_shiji__xianming" }
Fk:loadTranslationTable{
  ["ofl_shiji__luotong"] = "骆统",
  ["#ofl_shiji__luotong"] = "辨如悬河",
  ["illustrator:ofl_shiji__luotong"] = "凡果",

  ["~ofl_shiji__luotong"] = "官民政俗，日以凋敝，势不可久。",
}

General:new(extension, "ofl_shiji__sunshao", "wu", 3):addSkills { "ofl_shiji__dingyi", "ofl_shiji__zuici" }
Fk:loadTranslationTable{
  ["ofl_shiji__sunshao"] = "孙邵",
  ["#ofl_shiji__sunshao"] = "清庙之器",
  ["illustrator:ofl_shiji__sunshao"] = "枭瞳",

  ["~ofl_shiji__sunshao"] = "若得望朝野清明，邵死亦无憾……",
}

local duyu = General:new(extension, "ofl_shiji__duyu", "qun", 4)
duyu.subkingdom = "jin"
duyu:addSkills { "ofl_shiji__wuku", "ofl_shiji__sanchen" }
Fk:loadTranslationTable{
  ["ofl_shiji__duyu"] = "杜预",
  ["#ofl_shiji__duyu"] = "弼朝博虬",
  ["illustrator:ofl_shiji__duyu"] = "枭瞳",

  ["~ofl_shiji__duyu"] = "此魂弃归泰山，永镇不轨之贼……",
}

General:new(extension, "ofl_shiji__xunchen", "qun", 3):addSkills { "ofl_shiji__weipo", "ofl_shiji__chenshi", "ofl_shiji__moushi" }
Fk:loadTranslationTable{
  ["ofl_shiji__xunchen"] = "荀谌",
  ["#ofl_shiji__xunchen"] = "谋刃略锋",
  ["illustrator:ofl_shiji__xunchen"] = "枭瞳",

  ["~ofl_shiji__xunchen"] = "吾死则死矣！岂可因主败而弃！",
}

General:new(extension, "ofl_shiji__godguojia", "god", 3):addSkills { "ofl_shiji__huishi", "ofl_shiji__tianyi", "ofl_shiji__huishig" }
Fk:loadTranslationTable{
  ["ofl_shiji__godguojia"] = "神郭嘉",
  ["#ofl_shiji__godguojia"] = "倚星折月",
  ["illustrator:ofl_shiji__godguojia"] = "M云涯",

  ["$zuoxing_ofl_shiji__godguojia1"] = "且为明公巧借天时。",
  ["$zuoxing_ofl_shiji__godguojia2"] = "借天秘力，佐公之事，感有荣焉。",
  ["~ofl_shiji__godguojia"] = "未及引动天能，竟已要坠入轮回……",
}

General:new(extension, "ofl_shiji__godxunyu", "god", 3):addSkills { "ofl_shiji__lingce", "ofl_shiji__dinghan", "tianzuo" }
Fk:loadTranslationTable{
  ["ofl_shiji__godxunyu"] = "神荀彧",
  ["#ofl_shiji__godxunyu"] = "洞心先识",
  ["illustrator:ofl_shiji__godxunyu"] = "三三画画了么",

  ["$tianzuo_ofl_shiji__godxunyu1"] = "主公有此四胜，纵绍强亦可败之。",
  ["$tianzuo_ofl_shiji__godxunyu2"] = "主公以有道之师伐不义之徒，胜之必矣。",
  ["~ofl_shiji__godxunyu"] = "君本起义兵匡国，今怎可生此异心……",
}

local yanghu = General:new(extension, "ofl_shiji__yanghu", "qun", 3)
yanghu.subkingdom = "jin"
yanghu:addSkills { "ofl_shiji__mingfa", "ofl_shiji__rongbei" }
Fk:loadTranslationTable{
  ["ofl_shiji__yanghu"] = "羊祜",
  ["#ofl_shiji__yanghu"] = "鹤德璋声",
  ["illustrator:ofl_shiji__yanghu"] = "凡果",

  ["~ofl_shiji__yanghu"] = "吾身虽殒，名可垂于竹帛……",
}

General:new(extension, "ofl_shiji__xujing", "shu", 3):addSkills { "ofl_shiji__boming", "ofl_shiji__ejian" }
Fk:loadTranslationTable{
  ["ofl_shiji__xujing"] = "许靖",
  ["#ofl_shiji__xujing"] = "篡贤取良",
  ["illustrator:ofl_shiji__xujing"] = "铁杵文化",

  ["~ofl_shiji__xujing"] = "靖获虚誉而得用，唯以荐才报君恩……",
}

General:new(extension, "ofl_shiji__zhangwen", "wu", 3):addSkills { "ofl_shiji__songshu", "gebo" }
Fk:loadTranslationTable{
  ["ofl_shiji__zhangwen"] = "张温",
  ["#ofl_shiji__zhangwen"] = "炜晔曜世",
  ["illustrator:ofl_shiji__zhangwen"] = "zoo",

  ["$gebo_ofl_shiji__zhangwen1"] = "高宗守丧而兴殷，成王德治以太平。",
  ["$gebo_ofl_shiji__zhangwen2"] = "化干戈玉帛，共伐乱贼。",
  ["~ofl_shiji__zhangwen"] = "臣未挟异心，请陛下明鉴……",
}

General:new(extension, "ofl_shiji__qiaogong", "wu", 3):addSkills { "ofl_shiji__yizhu", "luanchou" }
Fk:loadTranslationTable{
  ["ofl_shiji__qiaogong"] = "桥公",
  ["#ofl_shiji__qiaogong"] = "高风硕望",
  ["illustrator:ofl_shiji__qiaogong"] = "君桓文化",

  ["$luanchou_ofl_shiji__qiaogong1"] = "金玉结同心，天作成良缘。",
  ["$luanchou_ofl_shiji__qiaogong2"] = "姻缘夙世成，和顺从今定。",
  ["$gonghuan_ofl_shiji__qiaogong1"] = "魏似猛虎，吴蜀如羊，当此时势，复何虑也。",
  ["$gonghuan_ofl_shiji__qiaogong2"] = "两国当以联姻之谊，共抗魏国之击。",
  ["~ofl_shiji__qiaogong"] = "得婿如此，夫复何求……",
}

General:new(extension, "ofl_shiji__liuzhang", "qun", 3):addSkills { "ofl_shiji__yinge", "ofl_shiji__shiren", "ofl_shiji__jvyi" }
Fk:loadTranslationTable{
  ["ofl_shiji__liuzhang"] = "刘璋",
  ["#ofl_shiji__liuzhang"] = "半圭黯暗",
  ["illustrator:ofl_shiji__liuzhang"] = "",

  ["~ofl_shiji__liuzhang"] = "悔不听王累之言啊……",
}

General:new(extension, "ofl_shiji__liuba", "shu", 3):addSkills { "ofl_shiji__duanbi", "ofl_shiji__tongdu" }
Fk:loadTranslationTable{
  ["ofl_shiji__liuba"] = "刘巴",
  ["#ofl_shiji__liuba"] = "撰科行律",
  ["illustrator:ofl_shiji__liuba"] = "匠人绘",

  ["~ofl_shiji__liuba"] = "唉，国之兴亡，岂能改之……",
}

General:new(extension, "fhyx__zhugeshang", "shu", 3):addSkills { "ofl__sangu", "yizu" }
Fk:loadTranslationTable{
  ["fhyx__zhugeshang"] = "诸葛尚",
  ["#fhyx__zhugeshang"] = "碧落玄鹄",
  ["designer:fhyx__zhugeshang"] = "叫什么啊你妹",
  ["illustrator:fhyx__zhugeshang"] = "鬼画府",

  ["$yizu_fhyx__zhugeshang1"] = "自幼家学渊源，岂会看不穿此等伎俩？",
  ["$yizu_fhyx__zhugeshang2"] = "祖父在上，孩儿定不负诸葛之名！",
  ["~fhyx__zhugeshang"] = "今父既死于敌，我又何能独活？",
}

General:new(extension, "simayan", "jin", 3):addSkills { "juqi", "fengtu", "taishi" }
Fk:loadTranslationTable{
  ["simayan"] = "司马炎",
  ["#simayan"] = "晋武帝",
  ["illustrator:simayan"] = "鬼画府",
}

General:new(extension, "jiuding__huaxin", "wei", 3):addSkills { "ofl__caozhaoh", "ol__xibing" }
Fk:loadTranslationTable{
  ["jiuding__huaxin"] = "华歆",
  ["#jiuding__huaxin"] = "渊清玉洁",
  ["illustrator:jiuding__huaxin"] = "游漫美绘",

  ["$ol__xibing_jiuding__huaxin1"] = "息兵修士，以安边民。",
  ["$ol__xibing_jiuding__huaxin2"] = "止战息兵，仁爱为怀。",
  ["~jiuding__huaxin"] = "唯望君不忘所戒！",
}

General:new(extension, "jiuding__hanlong", "wei", 4):addSkills { "duwang", "ofl__cibei" }
Fk:loadTranslationTable{
  ["jiuding__hanlong"] = "韩龙",
  ["#jiuding__hanlong"] = "冯河易水",
  ["illustrator:jiuding__hanlong"] = "鬼宿一",

  ["$duwang_jiuding__hanlong1"] = "今怀徐夫人之匕，当以敌酋之颈试掌中青锋。",
  ["$duwang_jiuding__hanlong2"] = "昔荆轲慷歌以过易水，今某必以血染漠北。",
  ["~jiuding__hanlong"] = "大漠风起，可寄吾魂归南乎？",
}

General:new(extension, "chenshou", "shu", 3):addSkills { "chenzhi", "dianmo", "zaibi" }
Fk:loadTranslationTable {
  ["chenshou"] = "陈寿",
  ["#chenshou"] = "婉而成章",
  ["illustrator:chenshou"] = "小罗没想好",
}

for _, suit in ipairs { "spade", "club", "heart", "diamond" } do
  for i = 1, 13 do
    local name = ("%s%d__poker"):format(suit, i)
    Fk:loadTranslationTable { [name] = "扑克", [":" .. name] = "只是一张扑克而已" }
    local poker = fk.CreateCard {
      name = "&" .. name,
      type = Card.TypeBasic,
      skill = "poker_skill",
      is_passive = true,
    }
    extension:loadCardSkels { poker }
    extension:addCardSpec(name)
  end
end

General:new(extension, "caohuan", "wei", 3):addSkills { "junweic", "moran" }
Fk:loadTranslationTable {
  ["caohuan"] = "曹奂",
  ["#caohuan"] = "陈留王",
  ["illustrator:caohuan"] = "小罗没想好",
}

General:new(extension, "liuxuan", "shu", 4):addSkills { "sifen", "funanl" }
Fk:loadTranslationTable {
  ["liuxuan"] = "刘璿",
  ["#liuxuan"] = "暗渊龙吟",
  ["illustrator:liuxuan"] = "荆芥",
}

General:new(extension, "qshm__sunhao", "wu", 5):addSkills { "shezuo" }
Fk:loadTranslationTable {
  ["qshm__sunhao"] = "孙皓",
  ["#qshm__sunhao"] = "归命侯",
  ["illustrator:qshm__sunhao"] = "小罗没想好",
}

General:new(extension, "qshm__liuxie", "qun", 3):addSkills { "jixul", "youchong" }
Fk:loadTranslationTable {
  ["qshm__liuxie"] = "刘协",
  ["#qshm__liuxie"] = "山阳公",
  ["illustrator:qshm__liuxie"] = "荆芥",
}

General:new(extension, "qshm__simashi", "wei", 3):addSkills { "qshm__sanshi", "zhenrao", "qshm__chenlue" }
Fk:loadTranslationTable {
  ["qshm__simashi"] = "谋司马师",
  ["#qshm__simashi"] = "唯几成务",
  ["illustrator:qshm__simashi"] = "君桓文化",

  ["$zhenrao_qshm__simashi1"] = "敌将趁夜袭营，奈何孤患疾在身。",
  ["$zhenrao_qshm__simashi2"] = "众将何在？务必挡下袭营之人。",
  ["~qshm__simashi"] = "父兄未竟之业，万望子上珍之重之。",
}

General:new(extension, "qshm__godzhangjiao", "god", 3):addSkills { "qshm__yizhao", "sanshou", "qshm__sijun", "qshm__tianjie" }
Fk:loadTranslationTable {
  ["qshm__godzhangjiao"] = "神张角",
  ["#qshm__godzhangjiao"] = "末世的起首",
  ["illustrator:qshm__godzhangjiao"] = "六道目",

  ["$sanshou_qshm__godzhangjiao1"] = "贫道所求之道，匪富贵，匪长生，唯愿天下太平。",
  ["$sanshou_qshm__godzhangjiao2"] = "诸君刀利，可斩百头、万头，然可绝太平于人间否？",
  ["~qshm__godzhangjiao"] = "书中皆记王侯事，青史不载人间名。",
}

--神姜维

General:new(extension, "qshm__chengjiw", "wei", 4):addSkills { "qshm__kuangli", "xiongsi" }
Fk:loadTranslationTable {
  ["qshm__chengjiw"] = "成济",
  ["#qshm__chengjiw"] = "劣犬良弓",
  ["illustrator:qshm__chengjiw"] = "凝聚永恒",
}

General:new(extension, "qshm__zhaoxiang", "shu", 4, 4, General.Female):addSkills { "ty__fanghun", "qshm__fuhan" }
Fk:loadTranslationTable {
  ["qshm__zhaoxiang"] = "赵襄",
  ["#qshm__zhaoxiang"] = "拾梅鹊影",
  ["illustrator:qshm__zhaoxiang"] = "疾速K",

  ["$ty__fanghun_qshm__zhaoxiang1"] = "凝傲雪之梅为魄，英魂长存，独耀山河万古明！",
  ["$ty__fanghun_qshm__zhaoxiang2"] = "铸凌霜之寒成剑，青锋出鞘，斩尽天下不臣贼！",
  ["~qshm__zhaoxiang"] = "世受国恩，今当以身殉国。",
}

General:new(extension, "qshm__sunshangxiang", "shu", 4, 4, General.Female):addSkills { "liangzhu", "qshm__fanxiang" }
Fk:loadTranslationTable {
  ["qshm__sunshangxiang"] = "孙尚香",
  ["#qshm__sunshangxiang"] = "梦醉良缘",
  ["illustrator:qshm__sunshangxiang"] = "木美人",

  ["$liangzhu_qshm__sunshangxiang1"] = "呵呵，结发为夫妻，恩爱两不移！",
  ["$liangzhu_qshm__sunshangxiang2"] = "望君更上一层楼。",
  ["$xiaoji_qshm__sunshangxiang1"] = "如果不坚强，懦弱给谁看！",
  ["$xiaoji_qshm__sunshangxiang2"] = "待本姑娘再换把兵器！",
  ["~qshm__sunshangxiang"] = "一缕香魂散，空留枭姬祠。",
}

General:new(extension, "qshm__pangtong", "wu", 3):addSkills { "qshm__guolun", "qshm__songsang" }
Fk:loadTranslationTable {
  ["qshm__pangtong"] = "庞统",
  ["#qshm__pangtong"] = "南州士冠",
  ["illustrator:qshm__pangtong"] = "梦想君",

  ["$zhanji_qshm__pangtong1"] = "伴奂尔游矣，优游尔休矣。",
  ["$zhanji_qshm__pangtong2"] = "才华得现，放手一搏。",
  ["~qshm__pangtong"] = "言多必有失……",
}

General:new(extension, "qshm__buzhi", "wu", 3):addSkills { "qshm__hongde", "dingpan" }
Fk:loadTranslationTable {
  ["qshm__buzhi"] = "步骘",
  ["#qshm__buzhi"] = "积跬靖边",
  ["illustrator:qshm__buzhi"] = "凡果",

  ["$dingpan_qshm__buzhi1"] = "平定叛乱，乃为臣之职。",
  ["$dingpan_qshm__buzhi2"] = "武陵百越蠢蠢欲动，骘定当平定其乱。",
  ["~qshm__buzhi"] = "交州叛军尚存，望陛下留心。",
}

General:new(extension, "qshm__yanjun", "wu", 3):addSkills { "qshm__guanchao", "xunxian" }
Fk:loadTranslationTable {
  ["qshm__yanjun"] = "严畯",
  ["#qshm__yanjun"] = "志存补益",
  ["illustrator:qshm__yanjun"] = "铁杵文化",

  ["$xunxian_qshm__yanjun1"] = "吾文治略胜一筹，子明武功远胜于我。",
  ["$xunxian_qshm__yanjun2"] = "人，才各有异，各处其宜，国乃兴矣。",
  ["~qshm__yanjun"] = "著作已成，再无憾矣……",
}

General:new(extension, "qshm__zumao", "wu", 4):addSkills { "qshm__yinbing", "juedi" }
Fk:loadTranslationTable {
  ["qshm__zumao"] = "祖茂",
  ["#qshm__zumao"] = "碧血染赤帻",
  ["illustrator:qshm__zumao"] = "zoo",

  ["$juedi_qshm__zumao1"] = "",
  ["$juedi_qshm__zumao2"] = "",
  ["~qshm__zumao"] = "",
}

General:new(extension, "qshm__dingfeng", "wu", 4):addSkills { "ol__duanbing", "qshm__fenxun" }
Fk:loadTranslationTable {
  ["qshm__dingfeng"] = "丁奉",
  ["#qshm__dingfeng"] = "清侧重臣",
  ["illustrator:qshm__dingfeng"] = "鬼画府",

  ["$ol__duanbing_qshm__dingfeng1"] = "置鱼肠短匕，击渊潭蛟龙，寸险寸强！",
  ["$ol__duanbing_qshm__dingfeng2"] = "操三尺之桨，可驭十丈龙舟，劈波斩浪！",
  ["~qshm__dingfeng"] = "竟有人比我快！",
}

General:new(extension, "qshm__lusu", "wu", 3):addSkills { "qshm__lvyuan", "qshm__hezong" }
Fk:loadTranslationTable {
  ["qshm__lusu"] = "极鲁肃",
  ["#qshm__lusu"] = "独断的外交家",
  ["illustrator:qshm__lusu"] = "黯荧岛",

  ["~qshm__lusu"] = "将军虽神武命世，未必是曹操之敌……",
}

General:new(extension, "qshm__sunce", "wu", 4):addSkills { "mini__taoni", "qshm__pingjiang", "mini__dingye" }
Fk:loadTranslationTable {
  ["qshm__sunce"] = "极孙策",
  ["#qshm__sunce"] = "江东的小霸王",

  ["$mini__taoni_qshm__sunce1"] = "今吾雄踞江东，宵小何敢逞凶？",
  ["$mini__taoni_qshm__sunce2"] = "策受天子之封，以讨江表之逆！",
  ["$mini__dingye_qshm__sunce1"] = "吴会形胜，尽在我掌中！",
  ["$mini__dingye_qshm__sunce2"] = "大争之世，自有我称雄之地！",
  ["~qshm__sunce"] = "英雄气短，大业难成……",
}

General:new(extension, "qshm__caoshuang", "wei", 4):addSkills { "qshm__jianzhuan", "qshm__fanshi" }
Fk:loadTranslationTable {
  ["qshm__caoshuang"] = "谋曹爽",
  ["#qshm__caoshuang"] = "托孤傲臣",
  ["illustrator:qshm__caoshuang"] = "鬼画府",
  ["designer:qshm__caoshuang"] = "韩旭",

  ["~qshm__caoshuang"] = "我度太傅之意，不欲伤我兄弟耳……",
}

General:new(extension, "cqym__diaochan", "shu", 3, 3, General.Female):addSkills { "diyu", "fuyi", "jiuji" }
Fk:loadTranslationTable {
  ["cqym__diaochan"] = "貂蝉",
  ["#cqym__diaochan"] = "群芳之魁",
  ["illustrator:cqym__diaochan"] = "曲夜雀",
}

General:new(extension, "cqym__zhaoxiang", "shu", 4, 4, General.Female):addSkills { "qianling", "queying" }
Fk:loadTranslationTable {
  ["cqym__zhaoxiang"] = "赵襄",
  ["#cqym__zhaoxiang"] = "暗香吟雪",
  ["illustrator:cqym__zhaoxiang"] = "曲夜雀",
}

General:new(extension, "cqym__xingcai", "shu", 4, 4, General.Female):addSkills { "hengren", "danjue" }
Fk:loadTranslationTable {
  ["cqym__xingcai"] = "张星彩",
  ["#cqym__xingcai"] = "兰芷锋镝",
  ["illustrator:cqym__xingcai"] = "曲夜雀",
}

General:new(extension, "cqym__guanyinping", "shu", 4, 4, General.Female):addSkills { "saxue", "xianfeng" }
Fk:loadTranslationTable {
  ["cqym__guanyinping"] = "关银屏",
  ["#cqym__guanyinping"] = "铁衣蔷薇",
  ["illustrator:cqym__guanyinping"] = "曲夜雀",
}

General:new(extension, "luoguanzhong", "qun", 4):addSkills { "zhuhun", "jingshi", "ranhan" }
Fk:loadTranslationTable {
  ["luoguanzhong"] = "罗贯中",
  ["#luoguanzhong"] = "湖海散人",
  ["illustrator:luoguanzhong"] = "小罗没想好",
}

General:new(extension, "cqym__yuzhenzi", "qun", 4):addSkills { "cqym__huajing", "cqym__tianshou" }
Fk:loadTranslationTable {
  ["cqym__yuzhenzi"] = "玉真子",
  ["#cqym__yuzhenzi"] = "神功天授",
  ["illustrator:cqym__yuzhenzi"] = "铁杵",
}

General:new(extension, "cqym__lijue", "qun", 4, 6):addSkills { "cqym__langxi", "yisuan" }
Fk:loadTranslationTable {
  ["cqym__lijue"] = "李傕",
  ["#cqym__lijue"] = "奸谋恶勇",
  ["illustrator:cqym__lijue"] = "吴涛",

  ["$yisuan_cqym__lijue1"] = "凡事三虑，不日可比文和。",
  ["$yisuan_cqym__lijue2"] = "奉天子而令公卿，敢为天下先。",
  ["~cqym__lijue"] = "西凉之众，聚为群狼，分则散沙……",
}

General:new(extension, "cqym__chezhou", "wei", 4):addSkills { "cqym__shefuc", "pigua" }
Fk:loadTranslationTable {
  ["cqym__chezhou"] = "车胄",
  ["#cqym__chezhou"] = "当车螳臂",
  ["illustrator:cqym__chezhou"] = "",
}

General:new(extension, "cqym__zhugeliang", "qun", 3):addSkills { "cqym__yance", "cqym__fangqiu" }
Fk:loadTranslationTable {
  ["cqym__zhugeliang"] = "友诸葛亮",
  ["#cqym__zhugeliang"] = "龙骧九天",
  ["illustrator:cqym__zhugeliang"] = "MUMU",

  ["!cqym__zhugeliang"] = "三顾之恩何以报，今且出山卧龙吟。",
  ["~cqym__zhugeliang"] = "今生难聚一方，诸兄来世再遇。",
}

General:new(extension, "cqym__ahuinan", "qun", 4):addSkills { "cqym__jueman" }
Fk:loadTranslationTable {
  ["cqym__ahuinan"] = "阿会喃",
  ["#cqym__ahuinan"] = "维绳握雾",
  ["illustrator:cqym__ahuinan"] = "",
}

return extension
