local extension = Package("mini_extreme")
extension.extensionName = "mini"

extension:loadSkillSkelsByPath("./packages/mini/pkg/mini_extreme/skills")

Fk:loadTranslationTable{
  ["mini_extreme"] = "小程序-登峰造极",
  ["miniex"] = "极",
}

General:new(extension, "miniex__lvbu", "qun", 4):addSkills { "wushuang", "mini__xiaohu" }
Fk:loadTranslationTable{
  ["miniex__lvbu"] = "极吕布",
  ["#miniex__lvbu"] = "武的化身",
  ["illustrator:miniex__lvbu"] = "君桓文化",

  ["$wushuang_miniex__lvbu1"] = "此身此武，天下无双！",
  ["$wushuang_miniex__lvbu2"] = "乘赤兔，舞画戟，斩将破敌不过举手而为！",
  ["~miniex__lvbu"] = "我天下无敌，却不能与貂蝉共度余生了……",
}

General:new(extension, "miniex__daqiao", "wu", 3, 3, General.Female):addSkills { "mini__xiangzhi", "mini__jielie" }
Fk:loadTranslationTable{
  ["miniex__daqiao"] = "极大乔",
  ["#miniex__daqiao"] = "矜持之花",
  ["illustrator:miniex__daqiao"] = "匠人绘",

  ["~miniex__daqiao"] = "忆君如流水，日夜无歇时……",
}

General:new(extension, "miniex__xiaoqiao", "wu", 3, 3, General.Female):addSkills { "mini__tongxin", "mini__shaoyan" }
Fk:loadTranslationTable{
  ["miniex__xiaoqiao"] = "极小乔",
  ["#miniex__xiaoqiao"] = "矫情之花",
  ["illustrator:miniex__xiaoqiao"] = "Jzeo",

  ["~miniex__xiaoqiao"] = "公瑾，好想你再拥我入怀……",
}

General:new(extension, "miniex__guojia", "wei", 3):addSkills { "mini_dingce", "mini_suanlve" }
Fk:loadTranslationTable{
  ["miniex__guojia"] = "极郭嘉",
  ["#miniex__guojia"] = "早终的先知",
  ["illustrator:miniex__guojia"] = "匠人绘",

  ["$miaoji_miniex__guojia1"] = "计能规于未肇，虑能防于未然。",
  ["$miaoji_miniex__guojia2"] = "心静则神策生，虑远则计谋成。",
  ["~miniex__guojia"] = "经此一别，已无再见之日……",
}

General:new(extension, "miniex__caocao", "wei", 4):addSkills { "mini_delu", "mini_zhujiu" }
Fk:loadTranslationTable{
  ["miniex__caocao"] = "极曹操",
  ["#miniex__caocao"] = "魏武帝",
  ["illustrator:miniex__caocao"] = "铁杵",

  ["~miniex__caocao"] = "吾之一生或负天下，然终不负己心。",
}

General:new(extension, "miniex__simayi", "wei", 3):addSkills { "mini_yinren", "mini_duoquan" }
Fk:loadTranslationTable{
  ["miniex__simayi"] = "极司马懿",
  ["#miniex__simayi"] = "狼顾之鬼",
  ["illustrator:miniex__simayi"] = "暗金",

  ["~miniex__simayi"] = "辟基立业，就交于子元了……",
}

General:new(extension, "miniex__machao", "shu", 4):addSkills { "mini_qipao", "mini_zhuixi" }
Fk:loadTranslationTable{
  ["miniex__machao"] = "极马超",
  ["#miniex__machao"] = "一骑当千",
  ["illustrator:miniex__machao"] = "匠人绘",

  ["~miniex__machao"] = "曹贼！战场再见，吾必杀汝！",
}

General:new(extension, "miniex__zhugeliang", "shu", 3):addSkills { "mini_sangu", "mini_yanshi" }
Fk:loadTranslationTable{
  ["miniex__zhugeliang"] = "极诸葛亮",
  ["#miniex__zhugeliang"] = "卧龙",
  ["illustrator:miniex__zhugeliang"] = "聚一",

  ["$miaoji_miniex__zhugeliang1"] = "大梦先觉，感三顾之诚，布天下三分。",
  ["$miaoji_miniex__zhugeliang2"] = "卧龙初晓，铭鱼水之情，托死生之志。",
  ["~miniex__zhugeliang"] = "君臣鱼水犹昨日，煌煌天命终不归……",
}

General:new(extension, "miniex__huangyueying", "shu", 3, 3, General.Female):addSkills { "mini_miaobi", "mini_huixin" }
Fk:loadTranslationTable{
  ["miniex__huangyueying"] = "极黄月英",
  ["#miniex__huangyueying"] = "归隐的杰女",
  ["illustrator:miniex__huangyueying"] = "鹿田",

  ["~miniex__huangyueying"] = "纨质陨残暮，思旧梦魂远。",
}

General:new(extension, "miniex__yuanshao", "qun", 4):addSkills { "mini_zunbei", "mini_mengshou" }
Fk:loadTranslationTable{
  ["miniex__yuanshao"] = "极袁绍",
  ["#miniex__yuanshao"] = "高贵的名门",
  ["illustrator:miniex__yuanshao"] = "鹿田",

  ["~miniex__yuanshao"] = "思谋无断，始至今日……",
}

General:new(extension, "miniex__xuchu", "wei", 4):addSkills { "mini_huhou", "mini_wuwei" }
Fk:loadTranslationTable{
  ["miniex__xuchu"] = "极许褚",
  ["#miniex__xuchu"] = "虎痴",
  ["illustrator:miniex__xuchu"] = "鹿田",

  ["~miniex__xuchu"] = "丞相，丞相！呃啊……",
}

General:new(extension, "miniex__lusu", "wu", 3):addSkills { "mini__lvyuan", "mini__hezong" }
Fk:loadTranslationTable{
  ["miniex__lusu"] = "极鲁肃",
  ["#miniex__lusu"] = "独断的外交家",
  ["illustrator:miniex__lusu"] = "君桓文化",

  ["~miniex__lusu"] = "孙刘永结一心，天下必归吾主，咳咳咳……",
}

General:new(extension, "miniex__sunce", "wu", 4):addSkills { "mini__taoni", "mini__pingjiang", "mini__dingye" }
Fk:loadTranslationTable{
  ["miniex__sunce"] = "极孙策",
  ["#miniex__sunce"] = "江东的小霸王",
  ["illustrator:miniex__sunce"] = "杭州新艺族",

  ["~miniex__sunce"] = "有众卿鼎力相辅，仲谋必成大事。",
}

General:new(extension, "miniex__xunyu", "wei", 3):addSkills { "mini_wangzuo", "mini_juxian", "mini_xianshi" }
Fk:loadTranslationTable{
  ["miniex__xunyu"] = "极荀彧",
  ["#miniex__xunyu"] = "王佐之才",
  ["illustrator:miniex__xunyu"] = "君桓文化",

  ["~miniex__xunyu"] = "初旨可共图，殊途难同归。",
}

General:new(extension, "miniex__zhenji", "wei", 3, 3, General.Female):addSkills { "mini_shenfu", "mini_siyuan" }
Fk:loadTranslationTable{
  ["miniex__zhenji"] = "极甄姬",
  ["#miniex__zhenji"] = "薄幸的美人",
  ["illustrator:miniex__zhenji"] = "君桓文化",

  ["~miniex__zhenji"] = "以发覆面，何等凄凉……",
}

General:new(extension, "miniex__caiwenji", "qun", 3, 3, General.Female):addSkills { "mini__beijia", "mini__sifu" }
Fk:loadTranslationTable{
  ["miniex__caiwenji"] = "极蔡文姬",
  ["#miniex__caiwenji"] = "异乡的孤女",
  ["illustrator:miniex__caiwenji"] = "君桓文化",

  ["~miniex__caiwenji"] = "怨兮欲问天，天苍苍兮上无缘……",
}

General:new(extension, "miniex__sunquan", "wu", 4):addSkills { "mini__zongxi", "mini__luheng" }
Fk:loadTranslationTable{
  ["miniex__sunquan"] = "极孙权",
  ["#miniex__sunquan"] = "年轻的贤君",
  ["illustrator:miniex__sunquan"] = "君桓文化",

  ["~miniex__sunquan"] = "余子碌碌，竟无承位之人。",
}

General:new(extension, "miniex__zhouyu", "wu", 3):addSkills { "mini__yingrui", "mini__fenli" }
Fk:loadTranslationTable{
  ["miniex__zhouyu"] = "极周瑜",
  ["#miniex__zhouyu"] = "大都督",
  ["illustrator:miniex__zhouyu"] = "君桓文化",

  ["~miniex__zhouyu"] = "伯符，瑜来也……",
}

General:new(extension, "miniex__guanyu", "shu", 4):addSkills { "mini__yihan", "mini__wuwei" }
Fk:loadTranslationTable{
  ["miniex__guanyu"] = "极关羽",
  ["#miniex__guanyu"] = "美髯公",
  ["illustrator:miniex__guanyu"] = "杭州新艺族",

  ["~miniex__guanyu"] = "大丈夫为忠为义，何惜死乎！",
}

General:new(extension, "miniex__jiangwei", "shu", 4):addSkills { "mini__gujin", "mini__qumou" }
Fk:loadTranslationTable{
  ["miniex__jiangwei"] = "极姜维",
  ["#miniex__jiangwei"] = "龙的衣钵",
  ["illustrator:miniex__jiangwei"] = "聚一",

  ["~miniex__jiangwei"] = "维怀补天之志，奈何孤掌难鸣……",
}

General:new(extension, "miniex__caozhi", "wei", 3):addSkills { "mini__caiyi", "mini__aoxiang" }
Fk:loadTranslationTable{
  ["miniex__caozhi"] = "极曹植",
  ["#miniex__caozhi"] = "八斗之才",
  ["illustrator:miniex__caozhi"] = "君桓文化",

  ["~miniex__caozhi"] = "月盈则亏，才溢辄殃……",
}

General:new(extension, "miniex__liubei", "shu", 4):addSkills { "mini__guizhi", "mini__hengyi" }
Fk:loadTranslationTable{
  ["miniex__liubei"] = "极刘备",
  ["#miniex__liubei"] = "乱世的枭雄",
  ["illustrator:miniex__liubei"] = "君桓文化",

  ["~miniex__liubei"] = "如今众寡势殊，不若北投公孙伯圭。",
}

General:new(extension, "miniex__zhurong", "shu", 4, 4, General.Female):addSkills { "mini__xiangwei", "mini__yanfeng" }
Fk:loadTranslationTable{
  ["miniex__zhurong"] = "极祝融",
  ["#miniex__zhurong"] = "野性的女王",
  ["illustrator:miniex__zhurong"] = "君桓文化",

  ["~miniex__zhurong"] = "蒙丞相赐还，南中誓不再反……",
}

General:new(extension, "miniex__dongzhuo", "qun", 5):addSkills { "mini__weicheng", "mini__bianguan" }
Fk:loadTranslationTable{
  ["miniex__dongzhuo"] = "极董卓",
  [":miniex__dongzhuo"] = "魔王",
  ["illustrator:miniex__dongzhuo"] = "凝聚永恒",

  ["~miniex__dongzhuo"] = "洛阳已乱，不足久治，暂迁长安……",
}

General:new(extension, "miniex__hetaihou", "qun", 3, 3, General.Female):addSkills { "mini__fuyinh", "mini__qiangji" }
Fk:loadTranslationTable{
  ["miniex__hetaihou"] = "极何太后",
  ["#miniex__hetaihou"] = "弄权之蛇蝎",

  ["~miniex__hetaihou"] = "云軿何处去，金殿几时还。",
}

General:new(extension, "miniex__wangyi", "wei", 4, 4, General.Female):addSkills { "mini__zuoqing", "mini__jianchou" }
Fk:loadTranslationTable{
  ["miniex__wangyi"] = "极王异",
  ["#miniex__wangyi"] = "决意的巾帼",
  ["illustrator:miniex__wangyi"] = "君桓文化",

  ["~miniex__wangyi"] = "今事不成，但求速死而已，岂能苟生！",
}

General:new(extension, "miniex__zhangchunhua", "wei", 3, 3, General.Female):addSkills { "mini__juejue", "mini__qingshiz", "mini__qingjuez" }
Fk:loadTranslationTable{
  ["miniex__zhangchunhua"] = "极张春华",
  ["#miniex__zhangchunhua"] = "冷血皇后",

  ["~miniex__zhangchunhua"] = "消逝，或许是最好的解脱……",
}

General:new(extension, "miniex__zhangfei", "shu", 4):addSkills { "mini__hupo", "mini__hanxing" }
Fk:loadTranslationTable{
  ["miniex__zhangfei"] = "极张飞",
  ["#miniex__zhangfei"] = "万夫不当",
  ["illustrator:miniex__zhangfei"] = "凝聚永恒",

  ["~miniex__zhangfei"] = "酒壮吾威，必坏吾事啊……",
}

General:new(extension, "miniex__kongrong", "qun", 3):addSkills { "mini__zhengren", "mini__jijian" }
Fk:loadTranslationTable{
  ["miniex__kongrong"] = "极孔融",
  ["#miniex__kongrong"] = "凛然重义",

  ["~miniex__kongrong"] = "生存多疑虑，长寝万事毕。",
}

General:new(extension, "miniex__caopi", "wei", 3):addSkills { "mini__chaowei", "mini__enshe" }
Fk:loadTranslationTable{
  ["miniex__caopi"] = "极曹丕",
  ["#miniex__caopi"] = "霸业的继承者",
  ["illustrator:miniex__caopi"] = "新艺族",

  ["~miniex__caopi"] = "吴蜀未服，不朽之业难成矣……",
}

General:new(extension, "miniex__luxun", "wu", 3):addSkills { "mini__qianmou", "mini__weiwol" }
Fk:loadTranslationTable{
  ["miniex__luxun"] = "极陆逊",
  ["#miniex__luxun"] = "儒生雄才",
  ["illustrator:miniex__luxun"] = "君桓文化",

  ["~miniex__luxun"] = "若能消至尊之虑，臣愿以死了之！",
}

General:new(extension, "miniex__xinxianying", "wei", 3, 3, General.Female):addSkills { "mini__yanzhengs", "mini__gaojie" }
Fk:loadTranslationTable{
  ["miniex__xinxianying"] = "极辛宪英",
  ["#miniex__xinxianying"] = "名门智女",

  ["~miniex__xinxianying"] = "吾死后，望万事从简，以持家道。",
}

General:new(extension, "miniex__dianwei", "wei", 4, 5):addSkills { "mini__kangyong", "mini__qingqu" }
Fk:loadTranslationTable{
  ["miniex__dianwei"] = "极典韦",
  ["#miniex__dianwei"] = "古之恶来",

  ["~miniex__dianwei"] = "若保曹公万全，何惜典韦此躯！",
}

General:new(extension, "miniex__sunshangxiang", "wu", 4, 4, General.Female):addSkills { "mini__xiaojie", "mini__jiaohao" }
Fk:loadTranslationTable{
  ["miniex__sunshangxiang"] = "极孙尚香",
  ["#miniex__sunshangxiang"] = "弓腰姬",

  ["~miniex__sunshangxiang"] = "夫君执意伐吴，岂不念昔年伉俪之情？",
}

General:new(extension, "miniex__zhaoyun", "shu", 4):addSkills { "mini__longyis", "mini__talan", "mini__jueyaq" }
Fk:loadTranslationTable{
  ["miniex__zhaoyun"] = "极赵云",
  ["#miniex__zhaoyun"] = "虎威将军",
  ["illustrator:miniex__zhaoyun"] = "鬼画府",

  ["~miniex__zhaoyun"] = "北伐未竟，壮志成空！",
}

General:new(extension, "miniex__xunyou", "wei", 3):addSkills { "mini__weimo", "mini__lance" }
Fk:loadTranslationTable{
  ["miniex__xunyou"] = "极荀攸",
  ["#miniex__xunyou"] = "曹魏的谋主",

  ["~miniex__xunyou"] = "望元常整书吾策，传于后世，余愿足矣。",
}

General:new(extension, "miniex__diaochan", "qun", 3, 3, General.Female):addSkills { "mini__xiaoshao", "mini__xianshang", "mini__aoyan" }
Fk:loadTranslationTable{
  ["miniex__diaochan"] = "极貂蝉",
  ["#miniex__diaochan"] = "绝世的舞姬",

  ["~miniex__diaochan"] = "妾身飘零，终得归去。",
}

General:new(extension, "miniex__taishici", "wu", 4):addSkills { "mini__jiaofengt", "mini__jizhit" }
Fk:loadTranslationTable{
  ["miniex__taishici"] = "极太史慈",
  ["#miniex__taishici"] = "笃烈之士",

  ["~miniex__taishici"] = "天数有时，无奈赍志而终。",
}

General:new(extension, "miniex__mayunlu", "shu", 4, 4, General.Female):addSkills { "mini__shoudi", "mini__chenglie" }
Fk:loadTranslationTable{
  ["miniex__mayunlu"] = "极马云騄",
  ["#miniex__mayunlu"] = "剑胆琴心",

  ["~miniex__mayunlu"] = "还望兄长，得雪父仇……",
}

General:new(extension, "miniex__jiaxu", "qun", 3):addSkills { "mini__quanbian", "mini__kuangshi", "mini__chenjie" }
Fk:loadTranslationTable{
  ["miniex__jiaxu"] = "极贾诩",
  ["#miniex__jiaxu"] = "冷酷的毒士",
}

General:new(extension, "miniex__guohuanghou", "wei", 3, 3, General.Female):addSkills { "mini__jichong", "mini__yifu" }
Fk:loadTranslationTable{
  ["miniex__guohuanghou"] = "极郭皇后",
  ["#miniex__guohuanghou"] = "月华驱霾",
}

General:new(extension, "miniex__bulianshi", "wu", 3, 3, General.Female):addSkills { "mini__shushan", "mini__buzhib" }
Fk:loadTranslationTable{
  ["miniex__bulianshi"] = "极步练师",
  ["#miniex__bulianshi"] = "无冕之后",
}

General:new(extension, "miniex__zhugeke", "wu", 4):addSkills { "miniex__xingbi", "miniex__xiangke" }
Fk:loadTranslationTable{
  ["miniex__zhugeke"] = "极诸葛恪",
  ["#miniex__zhugeke"] = "兴家赤族",
}

General:new(extension, "miniex__qinmi", "shu", 3):addSkills { "mini__gaogai", "mini__luntian", "mini__juejian" }
Fk:loadTranslationTable{
  ["miniex__qinmi"] = "极秦宓",
  ["#miniex__qinmi"] = "彻天之舌",
}

General:new(extension, "miniex__pangtong", "shu", 3):addSkills { "mini__taohuan", "mini__jiyup" }
Fk:loadTranslationTable{
  ["miniex__pangtong"] = "极庞统",
  ["#miniex__pangtong"] = "凤雏",
}

General:new(extension, "miniex__caorui", "wei", 3):addSkills { "mini__zhaoshou", "mini__hongye" }
Fk:loadTranslationTable{
  ["miniex__caorui"] = "极曹叡",
  ["#miniex__caorui"] = "天姿的明君",
}

General:new(extension, "miniex__yuanshu", "qun", 4):addSkills { "mini__fangming", "mini__pizu" }
Fk:loadTranslationTable{
  ["miniex__yuanshu"] = "极袁术",
  ["#miniex__yuanshu"] = "仲家帝",
}

General:new(extension, "miniex__lvmeng", "wu", 4):addSkills { "mini__qiuxue", "mini__fuyuan" }
Fk:loadTranslationTable{
  ["miniex__lvmeng"] = "极吕蒙",
  ["#miniex__lvmeng"] = "白衣渡江",
}

--General:new(extension, "miniex__simazhao", "wei", 4):addSkills { "mini__zhaoshi", "mini__jueju" }
Fk:loadTranslationTable{
  ["miniex__simazhao"] = "极司马昭",
  ["#miniex__simazhao"] = "四海威服",

  ["mini__zhaoshi"] = "昭威",
  [":mini__zhaoshi"] = "出牌阶段限一次，你可以令攻击范围内所有角色交给你零至一张牌。"..
  "然后若存活角色中，交给你牌最多的角色数小于等于剩余目标角色数，你令〖登极〗中未达成的一个条件视为已达成。",
  ["mini__dengji"] = "登极",
  [":mini__dengji"] = "锁定技，当你首次达成以下一项条件：使用两种颜色/三种类型/四种花色/五种字数的牌后；"..
  "你令以下一项数值永久+1并移除对应选项：手牌上限、每回合首次回复体力、〖昭威〗交给牌数量上下限、每回合首次造成伤害。"..
  "当你首次令一名其他角色进入濒死状态后，你移除一个选项，令之后〖登极〗增加的数值翻倍。当移除所有选项后，你获得〖昭心〗。",--手杀昭心
}

--General:new(extension, "miniex__chengong", "qun", 3):addSkills { "mini__zhaoshi", "mini__jueju" }
Fk:loadTranslationTable{
  ["miniex__chengong"] = "极陈宫",
  ["#miniex__chengong"] = "刚直壮烈",

  ["mini__zhaoshi"] = "肇势",
  [":mini__zhaoshi"] = "出牌阶段各限一次，你可以选择一项："..
  "1.交给一名其他角色一张手牌，若此牌是其手中点数最大的牌，则其可以将此牌当做【杀】使用；"..
  "2.令一名角色获得另一名角色的一张手牌，若此牌是后者手中点数最小的牌，则前者可以将此牌当做【杀】使用。",
  ["mini__jueju"] = "绝裾",
  [":mini__jueju"] = "每轮限一次，当你进入濒死状态时，你可以观看一名其他角色的手牌并分配其中至多一张红色牌。"..
  "若如此做，本回合其他角色不能对你使用【桃】。",
}

--General:new(extension, "miniex__wangyuanji", "wei", 3, 3, General.Female):addSkills { "mini__shuwen", "mini__sujian" }
Fk:loadTranslationTable{
  ["miniex__wangyuanji"] = "极王元姬",
  ["#miniex__wangyuanji"] = "清雅抑华",

  ["mini__shuwen"] = "淑问",
  [":mini__shuwen"] = "<a href='RhymeSkill'>韵律技</a>，每回合限一次，你失去手牌中或装备区中的非锦囊牌后，你可以："..
  "平：获得两张手牌中未拥有花色的牌；仄：令一名其他角色交给你一张牌。转韵：你使用一张锦囊牌结算结束后（每回合每种花色限一次）。",
  ["mini__sujian"] = "素简",
  [":mini__sujian"] = "出牌阶段限一次，你可以将手牌保留至每个花色各一张，然后将其余牌弃置或交给一名角色。"..
  "若弃牌数与保留花色数相同，你摸X张牌（X为你因此弃置牌的数量）。",
}

return extension
