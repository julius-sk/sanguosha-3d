local extension = Package:new("piracy_e")
extension.extensionName = "offline_new"

extension:loadSkillSkelsByPath("./packages/offline_new/pkg/piracy_e/skills")

Fk:loadTranslationTable {
  ["piracy_e"] = "线下-官盗E系列",

  ["henshin_skill"] = "<b>变身技：</b><br>当你满足技能描述的条件时，你获得对应的指示物；" ..
  "当该指示物达到上限时，你可以在对应时机变身：弃置判定区内所有牌，武将牌替换为对应的变身武将，原武将牌和变身武将牌体力值分别单独计算；" ..
  "当指示物消耗至0后，退出变身状态，替换回原来的武将牌。",
  ["mhsj"] = "闪耀战姬",
  ["mhsj2"] = "闪耀战姬",
  ["mrss"] = "未来战士",
  ["mrss2"] = "未来战士",
  ["ofl_ex2"] = "线下界",
  ["ofl_le"] = "线下",
  ["ofl_dle"] = "线下",
}

local generals = {} --绕过变量上限的东西

--E0026群雄逐鹿：
--黄巾之乱：神张梁 神张宝 神张角
--界桥之战：神袁绍 神文丑 神公孙瓒 神赵云
generals.ofl2__godjiaxu = General:new(extension, "ofl2__godjiaxu", "god", 3)
generals.ofl2__godjiaxu:addSkills { "ofl__bishi", "ofl__jianbing", "weimu" }
generals.ofl2__godjiaxu.headnote = "E0026群雄逐鹿"
Fk:loadTranslationTable {
  ["ofl2__godjiaxu"] = "神贾诩",
  ["#ofl2__godjiaxu"] = "乱世之观者",
  ["illustrator:ofl2__godjiaxu"] = "小牛",
}

generals.ofl2__fanchou = General:new(extension, "ofl2__fanchou", "qun", 4)
generals.ofl2__fanchou:addSkills { "ofl__yangwu" }
generals.ofl2__fanchou.headnote = "E0026群雄逐鹿"
Fk:loadTranslationTable {
  ["ofl2__fanchou"] = "樊稠",
  ["#ofl2__fanchou"] = "庸生变难",
  ["illustrator:ofl2__fanchou"] = "振金",
}

generals.ofl__wangyun = General:new(extension, "ofl__wangyun", "qun", 3)
generals.ofl__wangyun:addSkills { "ofl__lianji", "ofl__moucheng" }
generals.ofl__wangyun.headnote = "E0026群雄逐鹿"
Fk:loadTranslationTable {
  ["ofl__wangyun"] = "王允",
  ["#ofl__wangyun"] = "计随鞘出",
  ["illustrator:ofl__wangyun"] = "YanBai",
}

generals.es__caocao = General:new(extension, "es__caocao", "qun", 4)
generals.es__caocao:addSkills { "xiandao", "sancai", "yibing" }
generals.es__caocao.headnote = "E0033兵合一处"
Fk:loadTranslationTable {
  ["es__caocao"] = "曹操",
  ["#es__caocao"] = "谯水击蛟",
  ["illustrator:es__caocao"] = "墨心绘意",
}

generals.longyufei = General:new(extension, "longyufei", "shu", 3, 4, General.Female)
generals.longyufei:addSkills { "longyi", "zhenjue" }
generals.longyufei.headnote = "E0034暗金豪华版，S1044标准版·龙魂"
Fk:loadTranslationTable {
  ["longyufei"] = "龙羽飞",
  ["#longyufei"] = "将星之魂",
  ["illustrator:longyufei"] = "DH",
}

generals.ofl__goddianwei = General:new(extension, "ofl__goddianwei", "god", 5)
generals.ofl__goddianwei:addSkills { "ofl__poshi", "ofl__duanji", "ofl__sizhan", "ofl__huzhu" }
generals.ofl__goddianwei.headnote = "E0035问鼎中原"
Fk:loadTranslationTable {
  ["ofl__goddianwei"] = "神典韦",
  ["#ofl__goddianwei"] = "护主死战",
  ["illustrator:ofl__goddianwei"] = "波子",
}

generals.ofl__caoanmin = General:new(extension, "ofl__caoanmin", "wei", 4)
generals.ofl__caoanmin:addSkills { "ofl__kuishe" }
generals.ofl__caoanmin.headnote = "E0035问鼎中原"
Fk:loadTranslationTable {
  ["ofl__caoanmin"] = "曹安民",
  ["#ofl__caoanmin"] = "瓢取祸水",
  ["illustrator:ofl__caoanmin"] = "柏桦",
}

--官渡之战：神淳于琼 神张郃 神袁绍
generals.ofl2__godzhouyu = General:new(extension, "ofl2__godzhouyu", "god", 4)
generals.ofl2__godzhouyu:addSkills { "ofl__huoshen", "ofl__zonghuo", "ofl__fenyin" }
generals.ofl2__godzhouyu.headnote = "E0035问鼎中原"
Fk:loadTranslationTable {
  ["ofl2__godzhouyu"] = "神周瑜",
  ["#ofl2__godzhouyu"] = "红莲业火",
  ["illustrator:ofl2__godzhouyu"] = "蛋费鸡丁",
}

generals.ofl2__godzhugeliang = General:new(extension, "ofl2__godzhugeliang", "god", 4)
generals.ofl2__godzhugeliang:addSkills { "ofl__fengshen", "ofl__jifeng", "ofl__zhisuan" }
generals.ofl2__godzhugeliang.headnote = "E0035问鼎中原"
Fk:loadTranslationTable {
  ["ofl2__godzhugeliang"] = "神诸葛亮",
  ["#ofl2__godzhugeliang"] = "灭世鸹风",
  ["illustrator:ofl2__godzhugeliang"] = "alien",
}

generals.ofl3__guojia = General:new(extension, "ofl3__guojia", "wei", 3)
generals.ofl3__guojia:addSkills { "tiandu", "ex__yiji", "ofl__tongchou" }
generals.ofl3__guojia.headnote = "E0035问鼎中原"
Fk:loadTranslationTable {
  ["ofl3__guojia"] = "郭嘉",
  ["#ofl3__guojia"] = "奉孝再生",
  ["illustrator:ofl3__guojia"] = "石蝉",

  ["$tiandu_ofl3__guojia1"] = "天下本无事，庸人自扰之。",
  ["$tiandu_ofl3__guojia2"] = "天数可知，然终不可逆！",
  ["$ex__yiji_ofl3__guojia1"] = "君怜我才，我晓君志。",
  ["$ex__yiji_ofl3__guojia2"] = "逸骏骋天，可瞻天数。",
  ["~ofl3__guojia"] = "行事逆天，已知天命不眷……",
}

generals.ofl__godzhangliao = General:new(extension, "ofl__godzhangliao", "god", 4)
generals.ofl__godzhangliao:addSkills { "ofl__tuji", "ofl__weizhen", "ofl__zhiti" }
generals.ofl__godzhangliao.headnote = "E0037三分天下"
Fk:loadTranslationTable {
  ["ofl__godzhangliao"] = "神张辽",
  ["#ofl__godzhangliao"] = "威震逍遥津",
  ["illustrator:ofl__godzhangliao"] = "Thinking",
}

generals.ofl__godguanyu = General:new(extension, "ofl__godguanyu", "god", 5)
generals.ofl__godguanyu:addSkills { "ex__wusheng", "ofl__huwei" }
generals.ofl__godguanyu.headnote = "E0037三分天下"
Fk:loadTranslationTable {
  ["ofl__godguanyu"] = "神关羽",
  ["#ofl__godguanyu"] = "军神对决",
  ["illustrator:ofl__godguanyu"] = "biou09",
}

generals.ofl__godyujin = General:new(extension, "ofl__godyujin", "god", 8)
generals.ofl__godyujin:addSkills { "ofl__baixiang", "ofl2__zhuying" }
generals.ofl__godyujin.headnote = "E0037三分天下"
Fk:loadTranslationTable {
  ["ofl__godyujin"] = "神于禁",
  ["#ofl__godyujin"] = "讨暴坚垒",
  ["illustrator:ofl__godyujin"] = "biou09",
}

--定军山之战：神法正 神黄忠 神张郃 神夏侯渊
generals.ofl__mengda = General:new(extension, "ofl__mengda", "wei", 4)
generals.ofl__mengda.subkingdom = "shu"
generals.ofl__mengda:addSkills { "ofl__qiuan", "ofl__liangfan" }
generals.ofl__mengda.headnote = "E0037三分天下"
Fk:loadTranslationTable {
  ["ofl__mengda"] = "孟达",
  ["#ofl__mengda"] = "怠军反复",
  ["designer:ofl__mengda"] = "韩旭",
  ["illustrator:ofl__mengda"] = "张帅",

  ["~ofl__mengda"] = "吾一生寡信，今报应果然来矣……",
}

generals.ofl__wenyang = General:new(extension, "ofl__wenyang", "wei", 4)
generals.ofl__wenyang.subkingdom = "wu"
generals.ofl__wenyang:addSkills { "quedi", "ofl__choujue", "ofl__chuifeng", "ofl__chongjian" }
generals.ofl__wenyang.headnote = "E0041分久必合"
Fk:loadTranslationTable {
  ["ofl__wenyang"] = "文鸯",
  ["#ofl__wenyang"] = "独骑破军",
  ["illustrator:ofl__wenyang"] = "biou09",
}

generals.ofl__wenqin = General:new(extension, "ofl__wenqin", "wei", 4)
generals.ofl__wenqin.subkingdom = "wu"
generals.ofl__wenqin:addSkills { "ofl__jinfa" }
generals.ofl__wenqin.headnote = "E0041分久必合"
Fk:loadTranslationTable {
  ["ofl__wenqin"] = "文钦",
  ["#ofl__wenqin"] = "勇而无算",
  ["designer:ofl__wenqin"] = "逍遥鱼叔",
  ["illustrator:ofl__wenqin"] = "匠人绘-零二",

  ["~ofl__wenqin"] = "公休，汝这是何意，呃……",
}

generals.ofl2__zhonghui = General:new(extension, "ofl2__zhonghui", "wei", 4)
generals.ofl2__zhonghui:addSkills { "ofl__quanji", "ofl__paiyi" }
generals.ofl2__zhonghui.headnote = "E0041分久必合"
Fk:loadTranslationTable {
  ["ofl2__zhonghui"] = "钟会",
  ["#ofl2__zhonghui"] = "桀骜的野心家",
  ["illustrator:ofl2__zhonghui"] = "磐蒲",

  ["~ofl2__zhonghui"] = "吾机关算尽，却还是棋错一着……",
}

generals.ofl__sunchen = General:new(extension, "ofl__sunchen", "wu", 4)
generals.ofl__sunchen:addSkills { "ofl__shilus", "ofl__xiongnve" }
generals.ofl__sunchen.headnote = "E0041分久必合"
Fk:loadTranslationTable {
  ["ofl__sunchen"] = "孙綝",
  ["#ofl__sunchen"] = "食髓的朝堂客",
  ["designer:ofl__sunchen"] = "逍遥鱼叔",
  ["illustrator:ofl__sunchen"] = "depp",

  ["~ofl__sunchen"] = "愿陛下念臣昔日之功，陛下？陛下！！",
}

--E0051尊享版2023：曹丕 范疆张达
generals.ofl__duji = General:new(extension, "ofl__duji", "wei", 3)
generals.ofl__duji:addSkills { "ofl__yingshi", "ofl__andong" }
generals.ofl__duji.headnote = "E0051尊享版2023"
Fk:loadTranslationTable {
  ["ofl__duji"] = "杜畿",
  ["#ofl__duji"] = "卧镇京畿",
  ["illustrator:ofl__duji"] = "梦回唐朝_久吉",

  ["~ofl__duji"] = "先帝拔臣于微末，虽涉九死之地，亦不足相报。",
}

generals.ofl__xiahouxuan = General:new(extension, "ofl__xiahouxuan", "wei", 3)
generals.ofl__xiahouxuan:addSkills { "ofl__huanfu", "qingyix", "ofl__zeyue" }
generals.ofl__xiahouxuan.headnote = "E0051尊享版2023"
Fk:loadTranslationTable {
  ["ofl__xiahouxuan"] = "夏侯玄",
  ["#ofl__xiahouxuan"] = "明皎月影",
  ["illustrator:ofl__xiahouxuan"] = "MUMU",

  ["$qingyix_ofl__xiahouxuan1"] = "今大将军执政，各位何不各抒己见，以言其得失？",
  ["$qingyix_ofl__xiahouxuan2"] = "天下未定，诸位当为国而进忠言，不可缄默不语。",
  ["$zeyue_ofl__xiahouxuan1"] = "官才用人，国之柄也，岂可授予他人？",
  ["$zeyue_ofl__xiahouxuan2"] = "世家豪族把持朝政，实乃国之巨蠹！",
  ["~ofl__xiahouxuan"] = "吾岂苟存自客于寇虏乎？",
}

generals.ofl__liyan = General:new(extension, "ofl__liyan", "shu", 3)
generals.ofl__liyan:addSkills { "ofl__duliang", "ofl__fulin" }
generals.ofl__liyan.headnote = "E0051尊享版2023"
Fk:loadTranslationTable {
  ["ofl__liyan"] = "李严",
  ["#ofl__liyan"] = "矜风流务",
  ["illustrator:ofl__liyan"] = "zoo",
}

generals.ofl2__mayunlu = General:new(extension, "ofl2__mayunlu", "shu", 4, 4, General.Female)
generals.ofl2__mayunlu:addSkills { "ofl2__fengpo", "mashu" }
generals.ofl2__mayunlu.headnote = "E0051尊享版2023"
Fk:loadTranslationTable {
  ["ofl2__mayunlu"] = "马云騄",
  ["#ofl2__mayunlu"] = "剑胆琴心",
  ["illustrator:ofl2__mayunlu"] = "石蝉",
}

generals.ofl__guanyinping = General:new(extension, "ofl__guanyinping", "shu", 3, 3, General.Female)
generals.ofl__guanyinping:addSkills { "ol__xuehen", "ol__huxiao", "ofl__wuji" }
generals.ofl__guanyinping.headnote = "E0051尊享版2023"
Fk:loadTranslationTable{
  ["ofl__guanyinping"] = "关银屏",
  ["#ofl__guanyinping"] = "武姬",
  ["illustrator:ofl__guanyinping"] = "DH",
}

generals.ofl__huangquan = General:new(extension, "ofl__huangquan", "shu", 3)
generals.ofl__huangquan:addSkills { "ofl__dianhu", "ofl__jianji" }
generals.ofl__huangquan.headnote = "E0051尊享版2023"
Fk:loadTranslationTable {
  ["ofl__huangquan"] = "黄权",
  ["#ofl__huangquan"] = "道绝殊途",
  ["illustrator:ofl__huangquan"] = "凝聚永恒",
}

generals.ofl__guozhao = General:new(extension, "ofl__guozhao", "wei", 3, 3, General.Female)
generals.ofl__guozhao:addSkills { "ofl__pianchong", "ofl__zunwei" }
generals.ofl__guozhao.headnote = "E8002全武将大合集奢华版"
Fk:loadTranslationTable {
  ["ofl__guozhao"] = "郭照",
  ["#ofl__guozhao"] = "碧海青天",
  ["illustrator:ofl__guozhao"] = "张晓溪",

  ["~ofl__guozhao"] = "红袖揾烟雨，泪尽垂青花。",
}

generals.zhouji = General:new(extension, "zhouji", "wu", 3, 3, General.Female)
generals.zhouji:addSkills { "ofl__yanmouz", "ofl__zhanyan", "ofl__yuhuo" }
generals.zhouji.headnote = "E14001T至宝"
Fk:loadTranslationTable {
  ["zhouji"] = "周姬",
  ["#zhouji"] = "江东的红莲",
  ["illustrator:zhouji"] = "xerez",
}

generals.ehuan = General:new(extension, "ehuan", "qun", 5)
generals.ehuan.subkingdom = "shu"
generals.ehuan:addSkills { "ofl__diwan", "ofl__suiluan", "ofl__conghan" }
generals.ehuan.headnote = "E14001T匡鼎炎汉"
Fk:loadTranslationTable {
  ["ehuan"] = "鄂焕",
  ["#ehuan"] = "牙门汉将",
  ["illustrator:ehuan"] = "小强",
}

generals.ofl__zhonghui = General:new(extension, "ofl__zhonghui", "wei", 4)
generals.ofl__zhonghui:addSkills { "mouchuan", "zizhong", "jizun", "qingsuan" }
generals.ofl__zhonghui.headnote = "E7005T决战巅峰"
Fk:loadTranslationTable {
  ["ofl__zhonghui"] = "钟会",
  ["#ofl__zhonghui"] = "统定河山",
  ["cv:ofl__zhonghui"] = "Kazami（新月杀原创）",
  ["illustrator:ofl__zhonghui"] = "黯荧岛工作室",

  ["~ofl__zhonghui"] = "时也…命也…",
}

generals.ofl__zhouyu = General:new(extension, "ofl__zhouyu", "wu", 3)
generals.ofl__zhouyu:addSkills { "ofl__xiongzi", "ofl__zhanyanz" }
generals.ofl__zhouyu.headnote = "E5003T荆襄风云"
Fk:loadTranslationTable {
  ["ofl__zhouyu"] = "周瑜",
  ["#ofl__zhouyu"] = "雄姿英发",
  ["illustrator:ofl__zhouyu"] = "魔奇士",
}

generals.ofl2__guanyu = General:new(extension, "ofl2__guanyu", "shu", 4)
generals.ofl2__guanyu:addSkills { "ofl2__wusheng", "guanjue", "nuzhan" }
generals.ofl2__guanyu.headnote = "E5003T荆襄风云"
Fk:loadTranslationTable {
  ["ofl2__guanyu"] = "关羽",
  ["#ofl2__guanyu"] = "美髯公",
  ["illustrator:ofl2__guanyu"] = "鬼画府",

  ["~ofl2__guanyu"] = "大哥知遇之恩，云长来世再报了……",
}

generals.godliubiao = General:new(extension, "godliubiao", "god", 4)
generals.godliubiao:addSkills { "xiongju", "fujing", "yongrong" }
generals.godliubiao.headnote = "E5003T荆襄风云"
Fk:loadTranslationTable {
  ["godliubiao"] = "神刘表",
  ["#godliubiao"] = "称雄荆襄",
  ["illustrator:godliubiao"] = "六道目",
}

generals.godcaoren = General:new(extension, "godcaoren", "god", 4)
generals.godcaoren:addSkills { "ofl__jushou" }
generals.godcaoren.headnote = "E5003T荆襄风云"
Fk:loadTranslationTable {
  ["godcaoren"] = "神曹仁",
  ["#godcaoren"] = "征南将军",
  ["illustrator:godcaoren"] = "凡果",
}

generals.tianchuan = General:new(extension, "tianchuan", "qun", 3, 3, General.Female)
generals.tianchuan:addSkills { "huying", "qianjing", "bianchi" }
generals.tianchuan.headnote = "E1002T全武将尊享"
Fk:loadTranslationTable {
  ["tianchuan"] = "田钏",
  ["#tianchuan"] = "潜行之狐",
  ["illustrator:tianchuan"] = "苍月白龙",
}

generals.ofl__jiling = General:new(extension, "ofl__jiling", "qun", 4)
generals.ofl__jiling:addSkills { "ofl__shuangren" }
generals.ofl__jiling.headnote = "E3005至臻·权谋"
Fk:loadTranslationTable {
  ["ofl__jiling"] = "纪灵",
  ["#ofl__jiling"] = "仲家的主将",
  ["illustrator:ofl__jiling"] = "铁杵文化",

  ["~ofl__jiling"] = "穷寇兵强势猛，拂意实在不敌呀……",
}

generals.penghu = General:new(extension, "penghu", "qun", 5)
generals.penghu:addSkills { "juqian", "zhepo", "yizhongp" }
generals.penghu:addRelatedSkill("insurrectionary&")
generals.penghu.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["penghu"] = "彭虎",
  ["#penghu"] = "鄱阳风浪",
  ["illustrator:penghu"] = "花弟",
}

generals.pengqi = General:new(extension, "pengqi", "qun", 3, 3, General.Female)
generals.pengqi:addSkills { "jushoup", "liaoluan", "huaying", "ofl__jizhong" }
generals.pengqi:addRelatedSkill("insurrectionary&")
generals.pengqi.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["pengqi"] = "彭绮",
  ["#pengqi"] = "百花缭乱",
  ["illustrator:pengqi"] = "xerez",
}

generals.luoli = General:new(extension, "luoli", "qun", 4)
generals.luoli:addSkills { "juluan", "xianxing" }
generals.luoli:addRelatedSkill("insurrectionary&")
generals.luoli.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["luoli"] = "罗厉",
  ["#luoli"] = "庐江义寇",
  ["illustrator:luoli"] = "红字虾",
}

generals.zulang = General:new(extension, "zulang", "qun", 5)
generals.zulang.subkingdom = "wu"
generals.zulang:addSkills { "xijun", "haokou", "ronggui" }
generals.zulang:addRelatedSkill("insurrectionary&")
generals.zulang.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["zulang"] = "祖郎",
  ["#zulang"] = "抵力坚存",
  ["illustrator:zulang"] = "XXX",
}

generals.cuilian = General:new(extension, "cuilian", "qun", 4)
generals.cuilian:addSkills { "tanlu", "jubian" }
generals.cuilian.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["cuilian"] = "崔廉",
  ["#cuilian"] = "缚树行鞭",
  ["illustrator:cuilian"] = "花花",
}

generals.ofl__xushu = General:new(extension, "ofl__xushu", "qun", 3)
generals.ofl__xushu.subkingdom = "shu"
generals.ofl__xushu:addSkills { "bimeng", "zhue", "fuzhux" }
generals.ofl__xushu.headnote = "E24001T至臻·侠客行"
Fk:loadTranslationTable {
  ["ofl__xushu"] = "单福",
  ["#ofl__xushu"] = "忠孝万全",
  ["illustrator:ofl__xushu"] = "木美人",
}

generals.ofl__godzhangjiao = General:new(extension, "ofl__godzhangjiao", "god", 4)
generals.ofl__godzhangjiao:addSkills { "ofl__mingdao", "ofl__zhongfu", "ofl__dangjing", "ofl__sanshou" }
generals.ofl__godzhangjiao.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["ofl__godzhangjiao"] = "神张角",
  ["#ofl__godzhangjiao"] = "庇佑万千",
  ["illustrator:ofl__godzhangjiao"] = "鬼画府",

  ["~ofl__godzhangjiao"] = "逆天而行，必遭天谴哪……",
}

generals.ofl__godzhangbao = General:new(extension, "ofl__godzhangbao", "god", 4)
generals.ofl__godzhangbao.hidden = true
generals.ofl__godzhangbao:addSkills { "ofl__zhouyuan", "ofl__zhaobing", "ofl__sanshou" }
generals.ofl__godzhangbao.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["ofl__godzhangbao"] = "神张宝",
  ["#ofl__godzhangbao"] = "庇佑万千",
  ["illustrator:ofl__godzhangbao"] = "NOVART",

  ["~ofl__godzhangbao"] = "咒术！为何失灵了？",
}

generals.ofl__godzhangliang = General:new(extension, "ofl__godzhangliang", "god", 4)
generals.ofl__godzhangliang.hidden = true
generals.ofl__godzhangliang:addSkills { "ofl__jijun", "ofl__fangtong", "ofl__sanshou" }
generals.ofl__godzhangliang.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["ofl__godzhangliang"] = "神张梁",
  ["#ofl__godzhangliang"] = "庇佑万千",
  ["illustrator:ofl__godzhangliang"] = "王强",

  ["~ofl__godzhangliang"] = "黄天之道，哥哥我们错了吗？",
}

generals.yanzhengh = General:new(extension, "yanzhengh", "qun", 4)
generals.yanzhengh:addSkills { "ofl__dishi", "ofl__xianxiang" }
generals.yanzhengh.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["yanzhengh"] = "严政",
  ["#yanzhengh"] = "献首投降",
  ["illustrator:yanzhengh"] = "Xiaoi",
}

generals.bairao = General:new(extension, "bairao", "qun", 5)
generals.bairao:addSkills { "ofl__huoyin" }
generals.bairao.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["bairao"] = "白绕",
  ["#bairao"] = "黑山寇首",
  ["illustrator:bairao"] = "君桓文化",
}

generals.busi = General:new(extension, "busi", "qun", 4, 6)
generals.busi:addSkills { "ofl__weiluan", "ofl__tianpan", "ofl__gaiming" }
generals.busi.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["busi"] = "卜巳",
  ["#busi"] = "黄巾渠帅",
  ["illustrator:busi"] = "千秋秋千秋",
}

generals.suigu = General:new(extension, "suigu", "qun", 5)
generals.suigu:addSkills { "ofl__tunquan", "ofl__qianjun" }
generals.suigu.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["suigu"] = "眭固",
  ["#suigu"] = "兔入犬城",
  ["illustrator:suigu"] = "君桓文化",
}

generals.heman = General:new(extension, "heman", "qun", 5, 6)
generals.heman:addSkills { "ofl__juedian", "ofl__nitian" }
generals.heman.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["heman"] = "何曼",
  ["#heman"] = "截天夜叉",
  ["illustrator:heman"] = "千秋秋千秋",
}

generals.yudu = General:new(extension, "yudu", "qun", 4)
generals.yudu:addSkills { "ofl__dafu", "ofl__jipin" }
generals.yudu.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["yudu"] = "于毒",
  ["#yudu"] = "劫富济贫",
  ["illustrator:yudu"] = "MUMU1",
}

generals.tangzhou = General:new(extension, "tangzhou", "qun", 4)
generals.tangzhou:addSkills { "ofl__jukou", "ofl__shupan" }
generals.tangzhou.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["tangzhou"] = "唐周",
  ["#tangzhou"] = "叛门高足",
  ["illustrator:tangzhou"] = "sky",
}

generals.bocai = General:new(extension, "bocai", "qun", 5)
generals.bocai:addSkills { "ofl__kunjun", "ofl__yingzhan", "ofl__cuiji" }
generals.bocai.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["bocai"] = "波才",
  ["#bocai"] = "黄巾执首",
  ["illustrator:bocai"] = "HOOO",
}

generals.chengyuanzhi = General:new(extension, "chengyuanzhi", "qun", 5)
generals.chengyuanzhi:addSkills { "ofl__wuxiao", "ofl__qianhu" }
generals.chengyuanzhi.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["chengyuanzhi"] = "程远志",
  ["#chengyuanzhi"] = "逆流而动",
  ["illustrator:chengyuanzhi"] = "HOOO",
}

generals.dengmao = General:new(extension, "dengmao", "qun", 5)
generals.dengmao:addSkills { "ofl__paoxi", "ofl__houying" }
generals.dengmao.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["dengmao"] = "邓茂",
  ["#dengmao"] = "逆势而行",
  ["illustrator:dengmao"] = "HOOO",
}

generals.gaosheng = General:new(extension, "gaosheng", "qun", 5)
generals.gaosheng:addSkills { "ofl__xiongshi", "ofl__difeng" }
generals.gaosheng.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["gaosheng"] = "高升",
  ["#gaosheng"] = "地公之锋",
  ["illustrator:gaosheng"] = "livsinno",
}

generals.fuyun = General:new(extension, "fuyun", "qun", 4)
generals.fuyun:addSkills { "ofl__suiqu", "ofl__yure" }
generals.fuyun.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["fuyun"] = "浮云",
  ["#fuyun"] = "黄天末代",
  ["illustrator:fuyun"] = "苍月白龙",
}

generals.taosheng = General:new(extension, "taosheng", "qun", 5)
generals.taosheng:addSkills { "ofl__zainei", "ofl__hanwei" }
generals.taosheng.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["taosheng"] = "陶升",
  ["#taosheng"] = "平汉将军",
  ["illustrator:taosheng"] = "佚名",
}

generals.ofl__nanhualaoxian = General:new(extension, "ofl__nanhualaoxian", "qun", 3)
generals.ofl__nanhualaoxian:addSkills { "ofl__yufeng", "mobile__tianshu" }
generals.ofl__nanhualaoxian.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["ofl__nanhualaoxian"] = "南华老仙",
  ["#ofl__nanhualaoxian"] = "冯虚御风",
  ["illustrator:ofl__nanhualaoxian"] = "JanusLausDeo",
}

generals.godhuangfusong = General:new(extension, "godhuangfusong", "god", 4)
generals.godhuangfusong:addSkills { "ofl__shice", "ofl__podai" }
generals.godhuangfusong.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["godhuangfusong"] = "神皇甫嵩",
  ["#godhuangfusong"] = "厥功至伟",
  ["cv:godhuangfusong"] = "妙啊（新月杀原创）",
  ["illustrator:godhuangfusong"] = "王宁",

  ["~godhuangfusong"] = "天下大乱兮市如墟，忠臣如梦兮复如痴。",
}

generals.godluzhi = General:new(extension, "godluzhi", "god", 4)
generals.godluzhi:addSkills { "ofl__zhengan", "ofl__weizhu", "ofl__zequan" }
generals.godluzhi.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["godluzhi"] = "神卢植",
  ["#godluzhi"] = "鏖战广宗",
  ["illustrator:godluzhi"] = "聚一_L.M.YANG",
}

generals.godzhujun = General:new(extension, "godzhujun", "god", 4)
generals.godzhujun:addSkills { "ofl__cheji", "ofl__jicui", "ofl__kuixiang" }
generals.godzhujun.headnote = "E5002汉末风云"
Fk:loadTranslationTable {
  ["godzhujun"] = "神朱儁",
  ["#godzhujun"] = "围师必阙",
  ["illustrator:godzhujun"] = "鱼仔",
}

generals.ofl__zhangrang = General:new(extension, "ofl__zhangrang", "qun", 4)
generals.ofl__zhangrang:addSkills { "ofl__taoluan", "changshi" }
generals.ofl__zhangrang.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__zhangrang"] = "张让",
  ["#ofl__zhangrang"] = "妄尊帝父",
  ["illustrator:ofl__zhangrang"] = "凡果",
}

generals.ofl__zhaozhong = General:new(extension, "ofl__zhaozhong", "qun", 4)
generals.ofl__zhaozhong:addSkills { "ofl__chiyan", "changshi" }
generals.ofl__zhaozhong.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__zhaozhong"] = "赵忠",
  ["#ofl__zhaozhong"] = "宦刑啄心",
  ["illustrator:ofl__zhaozhong"] = "凡果",
}

generals.ofl__sunzhang = General:new(extension, "ofl__sunzhang", "qun", 4)
generals.ofl__sunzhang:addSkills { "ofl__zimou", "changshi" }
generals.ofl__sunzhang.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__sunzhang"] = "孙璋",
  ["#ofl__sunzhang"] = "唯利是从",
  ["illustrator:ofl__sunzhang"] = "鬼画府",
}

generals.ofl__bilan = General:new(extension, "ofl__bilan", "qun", 4)
generals.ofl__bilan:addSkills { "ofl__picai", "changshi" }
generals.ofl__bilan.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__bilan"] = "毕岚",
  ["#ofl__bilan"] = "糜财广筑",
  ["illustrator:ofl__bilan"] = "鬼画府",
}

generals.ofl__xiayun = General:new(extension, "ofl__xiayun", "qun", 4)
generals.ofl__xiayun:addSkills { "ofl__yaozhuo", "changshi" }
generals.ofl__xiayun.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__xiayun"] = "夏恽",
  ["#ofl__xiayun"] = "言蔽朝尊",
  ["illustrator:ofl__xiayun"] = "铁杵文化",
}

generals.ofl__lisong = General:new(extension, "ofl__lisong", "qun", 4)
generals.ofl__lisong:addSkills { "ofl__kuiji", "changshi" }
generals.ofl__lisong.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__lisong"] = "栗嵩",
  ["#ofl__lisong"] = "道察衕异",
  ["illustrator:ofl__lisong"] = "铁杵文化",
}

generals.ofl__duangui = General:new(extension, "ofl__duangui", "qun", 4)
generals.ofl__duangui:addSkills { "ofl__chihe", "changshi" }
generals.ofl__duangui.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__duangui"] = "段珪",
  ["#ofl__duangui"] = "断途避圣",
  ["illustrator:ofl__duangui"] = "鬼画府",
}

generals.ofl__guosheng = General:new(extension, "ofl__guosheng", "qun", 4)
generals.ofl__guosheng:addSkills { "ofl__niqu", "changshi" }
generals.ofl__duangui.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__guosheng"] = "郭胜",
  ["#ofl__guosheng"] = "诱杀党朋",
  ["illustrator:ofl__guosheng"] = "鬼画府",
}

generals.ofl__gaowang = General:new(extension, "ofl__gaowang", "qun", 4)
generals.ofl__gaowang:addSkills { "ofl__miaoyu", "changshi" }
generals.ofl__gaowang.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__gaowang"] = "高望",
  ["#ofl__gaowang"] = "蛇蝎为药",
  ["illustrator:ofl__gaowang"] = "鬼画府",
}

generals.ofl__hankui = General:new(extension, "ofl__hankui", "qun", 4)
generals.ofl__hankui:addSkills { "ofl__xiaolu", "changshi" }
generals.ofl__hankui.headnote = "E11001T蛇年限定礼盒"
Fk:loadTranslationTable {
  ["ofl__hankui"] = "韩悝",
  ["#ofl__hankui"] = "贪财好贿",
  ["illustrator:ofl__hankui"] = "鬼画府",
}

generals.ofl__zhanghong = General:new(extension, "ofl__zhanghong", "wu", 3)
generals.ofl__zhanghong:addSkills { "ofl__quanqian", "ofl__rouke" }
generals.ofl__zhanghong.headnote = "E3007至臻-应变"
Fk:loadTranslationTable {
  ["ofl__zhanghong"] = "张纮",
  ["#ofl__zhanghong"] = "为世令器",
}

generals.yongkai = General:new(extension, "yongkai", "shu", 5)
generals.yongkai:addSkills { "xiaofany", "jiaohu", "quanpan", "huoluan" }
generals.yongkai.headnote = "E7006T肃问"
Fk:loadTranslationTable {
  ["yongkai"] = "雍闿",
  ["#yongkai"] = "惑动南中",
  ["illustrator:yongkai"] = "HIM",
}

generals.ofl__chezhou = General:new(extension, "ofl__chezhou", "wei", 6)
generals.ofl__chezhou:addSkills { "anmou", "tousuan" }
generals.ofl__chezhou.headnote = "E7006T肃问"
Fk:loadTranslationTable {
  ["ofl__chezhou"] = "车胄",
  ["#ofl__chezhou"] = "反受其害",
  ["illustrator:ofl__chezhou"] = "YanBai",
}

generals.caocaoyuanshao = General:new(extension, "caocaoyuanshao", "qun", 4)
generals.caocaoyuanshao.subkingdom = "wei"
generals.caocaoyuanshao:addSkills { "guibei", "jiechu", "daojue", "tuonan" }
generals.caocaoyuanshao.headnote = "E150017至臻-全武将典藏"
Fk:loadTranslationTable {
  ["caocaoyuanshao"] = "曹操袁绍",
  ["#caocaoyuanshao"] = "总角之交",
  ["illustrator:caocaoyuanshao"] = "荆芥",
}

generals.quexiaojiang = General:new(extension, "quexiaojiang", "qun", 4)
generals.quexiaojiang:addSkills { "yingzhen", "yuanjue", "aoyong" }
generals.quexiaojiang.headnote = "E9004T全武将太虚幻境"
Fk:loadTranslationTable {
  ["quexiaojiang"] = "曲阿小将",
  ["#quexiaojiang"] = "神人何惧",
  ["illustrator:quexiaojiang"] = "荆芥",
  ["cv:quexiaojiang"] = "notify（新月杀原创）",

  ["~quexiaojiang"] = "壮士同仇，唯死而已。",
}

generals.ofl__lijue = General:new(extension, "ofl__lijue", "qun", 6)
generals.ofl__lijue:addSkills { "cuixi", "jujun" }
generals.ofl__lijue.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__lijue"] = "李傕",
  ["#ofl__lijue"] = "奸谋恶勇",
  ["illustrator:ofl__lijue"] = "梦回唐朝",
}

generals.ofl__guosi = General:new(extension, "ofl__guosi", "qun", 4)
generals.ofl__guosi:addSkills { "sixi", "lvedao" }
generals.ofl__guosi.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__guosi"] = "郭汜",
  ["#ofl__guosi"] = "党豺为虐",
  ["illustrator:ofl__guosi"] = "MUMU",
}

generals.ofl__godjiaxu = General:new(extension, "ofl__godjiaxu", "god", 3)
generals.ofl__godjiaxu:addSkills { "sangluan", "shibaoj", "chuce", "longmu" }
generals.ofl__godjiaxu.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__godjiaxu"] = "神贾诩",
  ["#ofl__godjiaxu"] = "丧尸出笼",
  ["illustrator:ofl__godjiaxu"] = "一品咸鱼堡",
}

generals.ofl__zombie = General:new(extension, "ofl__zombie", "qun", 2, 4)
generals.ofl__zombie.hidden = true
generals.ofl__zombie:addSkills { "shibian", "ganran" }
generals.ofl__zombie.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__zombie"] = "丧尸",
  ["#ofl__zombie"] = "丧尸围城",
  ["illustrator:ofl__zombie"] = "YanBai",
}

generals.ofl2__wangyun = General:new(extension, "ofl2__wangyun", "qun", 3)
generals.ofl2__wangyun:addSkills { "ofl2__lianji", "ofl2__moucheng" }
generals.ofl2__wangyun.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl2__wangyun"] = "王允",
  ["#ofl2__wangyun"] = "忠魂不泯",
  ["illustrator:ofl2__wangyun"] = "L",
}

generals.ofl2__lvbu = General:new(extension, "ofl2__lvbu", "qun", 5)
generals.ofl2__lvbu:addSkills { "wushuang", "ofl2__liyu" }
generals.ofl2__lvbu.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl2__lvbu"] = "吕布",
  ["#ofl2__lvbu"] = "武的化身",
  ["illustrator:ofl2__lvbu"] = "SY",
}

generals.ofl__godcaocao = General:new(extension, "ofl__godcaocao", "god", 4)
generals.ofl__godcaocao:addSkills { "zhaozhao", "jieao" }
generals.ofl__godcaocao.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__godcaocao"] = "神曹操",
  ["#ofl__godcaocao"] = "挟圣诏王",
  ["illustrator:ofl__godcaocao"] = "云涯",
}

generals.godlijueguosi = General:new(extension, "godlijueguosi", "god", 5)
generals.godlijueguosi:addSkills { "weiju", "sixiong" }
generals.godlijueguosi.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["godlijueguosi"] = "神李傕郭汜",
  ["#godlijueguosi"] = "祸乱长安",
  ["illustrator:godlijueguosi"] = "旭",
}

generals.ofl__fanchou = General:new(extension, "ofl__fanchou", "qun", 4)
generals.ofl__fanchou:addSkills { "xingwei", "qianmu" }
generals.ofl__fanchou.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__fanchou"] = "樊稠",
  ["#ofl__fanchou"] = "庸生变难",
  ["illustrator:ofl__fanchou"] = "三道纹",
}

generals.ofl__zhangji = General:new(extension, "ofl__zhangji", "qun", 4)
generals.ofl__zhangji:addSkills { "silve", "suibian" }
generals.ofl__zhangji.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["ofl__zhangji"] = "张济",
  ["#ofl__zhangji"] = "武威雄豪",
  ["illustrator:ofl__zhangji"] = "君桓文化",
}

generals.godwangyun = General:new(extension, "godwangyun", "god", 4)
generals.godwangyun:addSkills { "anchao", "yurong", "ofl__dingxi" }
generals.godwangyun.headnote = "E5003长安风云"
Fk:loadTranslationTable {
  ["godwangyun"] = "神王允",
  ["#godwangyun"] = "百策御军",
  ["illustrator:godwangyun"] = "alien",
}

generals.ofl__liuxie = General:new(extension, "ofl__liuxie", "qun", 3)
generals.ofl__liuxie:addSkills { "tianzel", "zhaoyuan", "os__zhuiting" }
generals.ofl__liuxie.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__liuxie"] = "刘协",
  ["#ofl__liuxie"] = "汉献帝",
  ["illustrator:ofl__liuxie"] = "鬼画府",

  ["~ofl__liuxie"] = "傀儡天子，生不如死……",
}

generals.ofl__liuhong = General:new(extension, "ofl__liuhong", "qun", 4)
generals.ofl__liuhong:addSkills { "ofl__gezhi", "ofl__julian" }
generals.ofl__liuhong.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__liuhong"] = "刘宏",
  ["#ofl__liuhong"] = "汉灵帝",
  ["illustrator:ofl__liuhong"] = "匠人绘",

  ["~ofl__liuhong"] = "时也！命也！",
}

generals.ofl2__yuanshao = General:new(extension, "ofl2__yuanshao", "qun", 4)
generals.ofl2__yuanshao:addSkills { "hefa", "xueyi" }
generals.ofl2__yuanshao.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl2__yuanshao"] = "袁绍",
  ["#ofl2__yuanshao"] = "高贵的名门",
  ["illustrator:ofl2__yuanshao"] = "琛·美弟奇",

  ["$xueyi_ofl2__yuanshao1"] = "世受皇恩，威震海内！",
  ["$xueyi_ofl2__yuanshao2"] = "四世三公，名冠天下！",
  ["~ofl2__yuanshao"] = "我袁家，怎么会输！",
}

generals.ofl__zhangjiao = General:new(extension, "ofl__zhangjiao", "qun", 3)
generals.ofl__zhangjiao:addSkills { "huanlei", "xiandaoz", "huangtian" }
generals.ofl__zhangjiao.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__zhangjiao"] = "张角",
  ["#ofl__zhangjiao"] = "天公将军",
  ["illustrator:ofl__zhangjiao"] = "鬼画府",

  ["$huangtian_ofl__zhangjiao1"] = "黄天在上，福佑万民！",
  ["$huangtian_ofl__zhangjiao2"] = "汝等当日积善言、善行。",
  ["~ofl__zhangjiao"] = "逆天而行，必遭天谴哪……",
}

generals.ofl__sunquan = General:new(extension, "ofl__sunquan", "wu", 4)
generals.ofl__sunquan:addSkills { "henglv", "jiuyuan" }
generals.ofl__sunquan.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__sunquan"] = "孙权",
  ["#ofl__sunquan"] = "年轻的贤君",
  ["illustrator:ofl__sunquan"] = "大鬼",

  ["$jiuyuan_ofl__sunquan1"] = "爱卿勇烈，孤心甚安。",
  ["$jiuyuan_ofl__sunquan2"] = "幸得爱卿，不至有危。",
  ["~ofl__sunquan"] = "英雄志远，奈何坎坷难行……",
}

generals.ofl__sunce = General:new(extension, "ofl__sunce", "wu", 4)
generals.ofl__sunce:addSkills { "ofl__jiang", "zhiyang", "zhiba" }
generals.ofl__sunce.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__sunce"] = "孙策",
  ["#ofl__sunce"] = "江东的小霸王",
  ["illustrator:ofl__sunce"] = "M云涯",

  ["$zhiba_ofl__sunce1"] = "酣战强敌，正在此时！",
  ["$zhiba_ofl__sunce2"] = "将军要与我切磋武艺？有趣。",
  ["~ofl__sunce"] = "仲谋，孙家基业，就要靠你了……",
}

generals.ofl2__caopi = General:new(extension, "ofl2__caopi", "wei", 3)
generals.ofl2__caopi:addSkills { "cuanzun", "liufangc", "songwei" }
generals.ofl2__caopi.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl2__caopi"] = "曹丕",
  ["#ofl2__caopi"] = "霸业的继承者",
  ["illustrator:ofl2__caopi"] = "宋其金",

  ["$songwei_ofl2__caopi1"] = "魏王世子，定登大统！",
  ["$songwei_ofl2__caopi2"] = "千古霸业，只在今朝！",
  ["~ofl2__caopi"] = "大事未成，愧对先父……",
}

generals.ofl3__caocao = General:new(extension, "ofl3__caocao", "wei", 4)
generals.ofl3__caocao:addSkills { "xiongtu", "hujia" }
generals.ofl3__caocao.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl3__caocao"] = "曹操",
  ["#ofl3__caocao"] = "魏武帝",
  ["illustrator:ofl3__caocao"] = "Town",

  ["$hujia_ofl3__caocao1"] = "众将忠义，护我周全！",
  ["$hujia_ofl3__caocao2"] = "吾麾下，无人乎？",
  ["~ofl3__caocao"] = "旧疾复发，吾命……恐不久矣。",
}

generals.ofl__liushan = General:new(extension, "ofl__liushan", "shu", 3)
generals.ofl__liushan:addSkills { "fuxiang", "lezong", "ruoyu" }
generals.ofl__liushan.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__liushan"] = "刘禅",
  ["#ofl__liushan"] = "无为的真命主",
  ["illustrator:ofl__liushan"] = "凝聚永恒",

  ["$ruoyu_ofl__liushan1"] = "才思不足以济世，仁愗或可安民。",
  ["$ruoyu_ofl__liushan2"] = "风雨飘摇四十载，自欺若愚安此身……",
  ["$jijiang_ofl__liushan1"] = "季汉兴亡，皆系诸位爱卿之手！",
  ["$jijiang_ofl__liushan2"] = "长安路远，谁可替朕出征！",
  ["~ofl__liushan"] = "漫漫北伐路，独行梦中人……",
}

generals.ofl__liubei = General:new(extension, "ofl__liubei", "shu", 4)
generals.ofl__liubei:addSkills { "renwang", "jijiang" }
generals.ofl__liubei.headnote = "E7009T君霸天下"
Fk:loadTranslationTable {
  ["ofl__liubei"] = "刘备",
  ["#ofl__liubei"] = "乱世的枭雄",
  ["illustrator:ofl__liubei"] = "NOVART",

  ["$jijiang_ofl__liubei1"] = "汉将如云，竟无一人可出战？",
  ["$jijiang_ofl__liubei2"] = "汉室危亡，谁可扶之？",
  ["~ofl__liubei"] = "大业未成，心犹不甘呐！",
}

generals.ofl3__godmachao = General:new(extension, "ofl3__godmachao", "god", 5)
generals.ofl3__godmachao:addSkills { "qiangshu", "yuma" }
generals.ofl3__godmachao.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl3__godmachao"] = "神马超",
  ["#ofl3__godmachao"] = "麾骑撚枪",
  ["illustrator:ofl3__godmachao"] = "君桓文化",
}

generals.ofl__godxuchu = General:new(extension, "ofl__godxuchu", "god", 5)
generals.ofl__godxuchu:addSkills { "bozhan", "piwei" }
generals.ofl__godxuchu.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl__godxuchu"] = "神许褚",
  ["#ofl__godxuchu"] = "猛虎战骊",
  ["illustrator:ofl__godxuchu"] = "鬼画府",
}

generals.ofl2__caocao = General:new(extension, "ofl2__caocao", "wei", 4)
generals.ofl2__caocao:addSkills { "dingluan", "qianjiang" }
generals.ofl2__caocao.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl2__caocao"] = "曹操",
  ["#ofl2__caocao"] = "乱世的奸雄",
  ["illustrator:ofl2__caocao"] = "小牛",
}

generals.ofl__hansui = General:new(extension, "ofl__hansui", "qun", 4, 5)
generals.ofl__hansui:addSkills { "jubing", "ofl__xiongju" }
generals.ofl__hansui.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl__hansui"] = "韩遂",
  ["#ofl__hansui"] = "征西将军",
  ["illustrator:ofl__hansui"] = "磐蒲",
}

generals.ofl__xuhuang = General:new(extension, "ofl__xuhuang", "wei", 4)
generals.ofl__xuhuang:addSkills { "ofl__zhuying", "ofl__chiyuan" }
generals.ofl__xuhuang.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl__xuhuang"] = "徐晃",
  ["#ofl__xuhuang"] = "乘虚渡江",
  ["illustrator:ofl__xuhuang"] = "凝聚永恒",
}

generals.yangqiuq = General:new(extension, "yangqiuq", "qun", 5)
generals.yangqiuq:addSkills { "qifeng" }
generals.yangqiuq.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["yangqiuq"] = "杨秋",
  ["#yangqiuq"] = "似若无敌",
  ["illustrator:yangqiuq"] = "Neko",
}

generals.chengyi = General:new(extension, "chengyi", "qun", 4)
generals.chengyi:addSkills { "dutan" }
generals.chengyi.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["chengyi"] = "成宜",
  ["#chengyi"] = "气高志远",
  ["illustrator:chengyi"] = "陈鑫",
}

generals.houxuan = General:new(extension, "houxuan", "qun", 4)
generals.houxuan:addSkills { "zhongtao", "mashu" }
generals.houxuan.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["houxuan"] = "侯选",
  ["#houxuan"] = "合众复相",
  ["illustrator:houxuan"] = "陈鑫",
}

generals.ofl__zhanghe = General:new(extension, "ofl__zhanghe", "wei", 4)
generals.ofl__zhanghe:addSkills { "ofl__qiaobian" }
generals.ofl__zhanghe.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl__zhanghe"] = "张郃",
  ["#ofl__zhanghe"] = "料敌机先",
  ["illustrator:ofl__zhanghe"] = "君桓文化",

  ["~ofl__zhanghe"] = "统军之将，亦有身不由己之时……",
}

generals.ofl__zhuling = General:new(extension, "ofl__zhuling", "wei", 4)
generals.ofl__zhuling:addSkills { "ofl__zhanyi" }
generals.ofl__zhuling.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl__zhuling"] = "朱灵",
  ["#ofl__zhuling"] = "良将之亚",
  ["illustrator:ofl__zhuling"] = "新艺族",
}

generals.ofl3__jiaxu = General:new(extension, "ofl3__jiaxu", "wei", 3)
generals.ofl3__jiaxu:addSkills { "ofl__jianshu", "ofl__zhenlue" }
generals.ofl3__jiaxu.headnote = "E5004渭南风云"
Fk:loadTranslationTable {
  ["ofl3__jiaxu"] = "贾诩",
  ["#ofl3__jiaxu"] = "巧施间策",
  ["illustrator:ofl3__jiaxu"] = "匠人绘",

  ["~ofl3__jiaxu"] = "算无遗策，然终有疏漏。",
}

generals.ofl3__caopi = General:new(extension, "ofl3__caopi", "wei", 3)
generals.ofl3__caopi:addSkills { "ofl__qinyi", "ofl__jixin", "ofl__jiwei" }
generals.ofl3__caopi.headnote = "E1004一将成名精选合集"
Fk:loadTranslationTable {
  ["ofl3__caopi"] = "侠曹丕",
  ["#ofl3__caopi"] = "弃旧学新",
  ["illustrator:ofl3__caopi"] = "荆芥",
}

generals.ofl__caesar = General:new(extension, "ofl__caesar", "west", 4)
generals.ofl__caesar:addSkills { "ofl__ducai", "ofl__zhitong", "ofl__jiquan" }
generals.ofl__caesar.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ofl__caesar"] = "恺撒",
  ["#ofl__caesar"] = "无冕之皇",
  ["cv:ofl__caesar"] = "English Listening 900",
  ["illustrator:ofl__caesar"] = "绘绘子酱",

  ["~ofl__caesar"] = "Let's talk about something else.",
}

generals.macrinus = General:new(extension, "macrinus", "west", 4)
generals.macrinus:addSkills { "ofl__dengtian", "ofl__mingshu", "ofl__juedou" }
generals.macrinus.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["macrinus"] = "马克里努斯",
  ["#macrinus"] = "传奇的角斗士",
  ["illustrator:macrinus"] = "绘绘子酱",
}

generals.ardashirI = General:new(extension, "ardashirI", "west", 4)
generals.ardashirI:addSkills { "ofl__wanwang", "ofl__sashan", "ofl__nagong" }
generals.ardashirI.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ardashirI"] = "阿尔达希尔Ⅰ",
  ["#ardashirI"] = "萨珊的创始人",
  ["illustrator:ardashirI"] = "绘绘子酱",
}

generals.makang = General:new(extension, "makang", "west", 4)
generals.makang:addSkills { "ofl__xiru", "ofl__zongma", "mashu" }
generals.makang.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["makang"] = "马抗",
  ["#makang"] = "马米科尼扬",
  ["illustrator:makang"] = "绘绘子酱",
}

generals.ofl__yujin = General:new(extension, "ofl__yujin", "wei", 4)
generals.ofl__yujin:addSkills { "ofl__jieyue" }
generals.ofl__yujin.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ofl__yujin"] = "于禁",
  ["#ofl__yujin"] = "讨暴坚垒",
  ["illustrator:ofl__yujin"] = "Zero",
}

generals.ofl__zhangliao = General:new(extension, "ofl__zhangliao", "wei", 4)
generals.ofl__zhangliao:addSkills { "ofl__tuxi" }
generals.ofl__zhangliao.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ofl__zhangliao"] = "张辽",
  ["#ofl__zhangliao"] = "前将军",
  ["illustrator:ofl__zhangliao"] = "YanBai",
}

generals.ofl__yuejin = General:new(extension, "ofl__yuejin", "wei", 4)
generals.ofl__yuejin:addSkills { "ofl__xiaoguo" }
generals.ofl__yuejin.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ofl__yuejin"] = "乐进",
  ["#ofl__yuejin"] = "奋强突固",
  ["illustrator:ofl__yuejin"] = "巴萨小马",
}

generals.roma_warrior = General:new(extension, "roma_warrior", "west", 5)
generals.roma_warrior:addSkills { "ofl__benyong", "ofl__jiaozir" }
generals.roma_warrior.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["roma_warrior"] = "罗马力士",
  ["#roma_warrior"] = "国王的精锐",
  ["illustrator:roma_warrior"] = "黑桃J",
}

generals.hubaoduwei = General:new(extension, "hubaoduwei", "wei", 4)
generals.hubaoduwei:addSkills { "zhenwei", "ofl__daidi" }
generals.hubaoduwei.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["hubaoduwei"] = "虎豹都尉",
  ["#hubaoduwei"] = "护卫将军",
  ["illustrator:hubaoduwei"] = "蚂蚁君",
}

generals.envoy = General:new(extension, "envoy", "wei", 3)
generals.envoy:addSkills { "ofl__dizhao", "chenjie" }
generals.envoy.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["envoy"] = "使臣",
  ["#envoy"] = "奉诏出使",
  ["illustrator:envoy"] = "蒋斯成",
}

generals.ofl__qibing = General:new(extension, "ofl__qibing", "qun", 4)
generals.ofl__qibing:addSkills { "ofl__jixiq", "mashu" }
generals.ofl__qibing.headnote = "E5006欧陆风云"
Fk:loadTranslationTable {
  ["ofl__qibing"] = "骑兵",
  ["#ofl__qibing"] = "凉州铁骑",
  ["illustrator:ofl__qibing"] = "李敏然",
}

generals.ofl__hetaihou = General:new(extension, "ofl__hetaihou", "qun", 3, 3, General.Female)
generals.ofl__hetaihou:addSkills { "ofl__zhendu", "sp__qiluan" }
generals.ofl__hetaihou.headnote = "ZH046T云起龙襄：魏昂龙兴"
Fk:loadTranslationTable {
  ["ofl__hetaihou"] = "何太后",
  ["#ofl__hetaihou"] = "太虚幻魇",
  ["illustrator:ofl__hetaihou"] = "喵喵鬼树",

  ["$qiluan_ofl__hetaihou1"] = "哼！若非吾兄命丧，区区尔等小人，安敢欺吾？",
  ["$qiluan_ofl__hetaihou2"] = "无知小儿，竟敢出言不逊，本后必召吾兄雪耻为快！",
  ["~ofl__hetaihou"] = "这杯酒，终是到了我的面前。",
}

generals.ofl2__zhangrang = General:new(extension, "ofl2__zhangrang", "qun", 3)
generals.ofl2__zhangrang:addSkills { "ofl2__taoluan" }
generals.ofl2__zhangrang.headnote = "ZH046T云起龙襄：魏昂龙兴"
Fk:loadTranslationTable {
  ["ofl2__zhangrang"] = "张让",
  ["#ofl2__zhangrang"] = "太虚幻魇",
  ["illustrator:ofl2__zhangrang"] = "铁杵",

  ["~ofl2__zhangrang"] = "臣等殄灭，唯陛下自爱……（跳水声）",
}

generals.ofl__godzhouyu = General:new(extension, "ofl__godzhouyu", "god", 4)
generals.ofl__godzhouyu:addSkills { "ofl__qinyin", "ofl__yeyan" }
generals.ofl__godzhouyu.headnote = "ZH046T云起龙襄：魏昂龙兴"
Fk:loadTranslationTable {
  ["ofl__godzhouyu"] = "神周瑜",
  ["#ofl__godzhouyu"] = "赤壁的火神",
  ["illustrator:ofl__godzhouyu"] = "六爻",
}

generals.mhsj__lvlingqi = General:new(extension, "mhsj__lvlingqi", "qun", 4, 4, General.Female)
generals.mhsj__lvlingqi:addSkills { "guowu", "zhuangrong", "lvlingqi__moli" }
generals.mhsj__lvlingqi.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["mhsj__lvlingqi"] = "吕玲绮",
  ["#mhsj__lvlingqi"] = "无双虓姬",
  ["cv:mhsj__lvlingqi"] = "闲踏梧桐",
  ["illustrator:mhsj__lvlingqi"] = "君桓文化",

  ["$shenwei_mhsj__lvlingqi1"] = "继父神威，无坚不摧！",
  ["$shenwei_mhsj__lvlingqi2"] = "我乃温侯吕奉先之女！",
  ["$wushuang_mhsj__lvlingqi1"] = "猛将策良骥，长戟破敌营。",
  ["$wushuang_mhsj__lvlingqi2"] = "杀气腾剑戟，严风卷戎装。",
  ["~mhsj__lvlingqi"] = "父亲，女儿好累……",
}

generals.mhsj2__lvlingqi = General:new(extension, "mhsj2__lvlingqi", "qun", 4, 4, General.Female)
generals.mhsj2__lvlingqi:addSkills { "mhsj__henghui", "mhsj__moqi" }
generals.mhsj2__lvlingqi.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
generals.mhsj2__lvlingqi.hidden = true
Fk:loadTranslationTable {
  ["mhsj2__lvlingqi"] = "吕玲绮",
  ["#mhsj2__lvlingqi"] = "闪耀战姬",
  ["illustrator:mhsj2__lvlingqi"] = "塞拉斯",

  ["mhsj_chat_lvlingqi"] = "Starlight Ascension！",
}

generals.mhsj__wuguotai = General:new(extension, "mhsj__wuguotai", "wu", 3, 3, General.Female)
generals.mhsj__wuguotai:addSkills { "m_ex__ganlu", "buyi", "wuguotai__moli" }
generals.mhsj__wuguotai.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["mhsj__wuguotai"] = "吴国太",
  ["#mhsj__wuguotai"] = "武烈皇后",
  ["illustrator:mhsj__wuguotai"] = "李秀森",
}

generals.mhsj2__wuguotai = General:new(extension, "mhsj2__wuguotai", "wu", 3, 3, General.Female)
generals.mhsj2__wuguotai:addSkills { "mhsj__fengshou", "mhsj__susheng" }
generals.mhsj2__wuguotai.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
generals.mhsj2__wuguotai.hidden = true
Fk:loadTranslationTable {
  ["mhsj2__wuguotai"] = "吴国太",
  ["#mhsj2__wuguotai"] = "闪耀战姬",
  ["illustrator:mhsj2__wuguotai"] = "塞拉斯",

  ["mhsj_chat_wuguotai"] = "降临吧！属于我的真正姿态——",
}

generals.mhsj__dongwan = General:new(extension, "mhsj__dongwan", "qun", 3, 3, General.Female)
generals.mhsj__dongwan:addSkills { "shengdu", "jieling", "dongwan__moli" }
generals.mhsj__dongwan.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["mhsj__dongwan"] = "董绾",
  ["#mhsj__dongwan"] = "蜜言如鸩",
  ["illustrator:mhsj__dongwan"] = "游漫美绘",
}

generals.mhsj2__dongwan = General:new(extension, "mhsj2__dongwan", "qun", 3, 3, General.Female)
generals.mhsj2__dongwan:addSkills { "mhsj__shengyan", "mhsj__gongming" }
generals.mhsj2__dongwan.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
generals.mhsj2__dongwan.hidden = true
Fk:loadTranslationTable {
  ["mhsj2__dongwan"] = "董绾",
  ["#mhsj2__dongwan"] = "闪耀战姬",
  ["illustrator:mhsj2__dongwan"] = "克里斯",

  ["mhsj_chat_dongwan"] = "马猴烧酒，很行！",
}

generals.mhsj__ruiji = General:new(extension, "mhsj__ruiji", "wu", 4, 4, General.Female)
generals.mhsj__ruiji:addSkills { "wangyuan", "lingyin", "liying", "ruiji__moli" }
generals.mhsj__ruiji.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["mhsj__ruiji"] = "芮姬",
  ["#mhsj__ruiji"] = "柔荑弄钺",
  ["illustrator:mhsj__ruiji"] = "匠人绘",
}

generals.mhsj2__ruiji = General:new(extension, "mhsj2__ruiji", "wu", 4, 4, General.Female)
generals.mhsj2__ruiji:addSkills { "mhsj__shengcai", "mhsj__guanghui" }
generals.mhsj2__ruiji.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
generals.mhsj2__ruiji.hidden = true
Fk:loadTranslationTable {
  ["mhsj2__ruiji"] = "芮姬",
  ["#mhsj2__ruiji"] = "闪耀战姬",
  ["illustrator:mhsj2__ruiji"] = "克里斯",

  ["mhsj_chat_ruiji"] = "一天是哥布林，一辈子都是哥布林！",
}

generals.mhsj__zhenji = General:new(extension, "mhsj__zhenji", "wei", 3, 3, General.Female)
generals.mhsj__zhenji:addSkills { "ex__luoshen", "qingguo", "zhenji__moli" }
generals.mhsj__zhenji.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["mhsj__zhenji"] = "甄姬",
  ["#mhsj__zhenji"] = "薄幸的美人",
  ["illustrator:mhsj__zhenji"] = "Town",
}

generals.mhsj2__zhenji = General:new(extension, "mhsj2__zhenji", "wei", 3, 3, General.Female)
generals.mhsj2__zhenji:addSkills { "mhsj__jinghong", "mhsj__youlong", "mhsj__haiyou" }
generals.mhsj2__zhenji.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
generals.mhsj2__zhenji.hidden = true
Fk:loadTranslationTable {
  ["mhsj2__zhenji"] = "甄姬",
  ["#mhsj2__zhenji"] = "闪耀战姬",
  ["illustrator:mhsj2__zhenji"] = "克里斯",

  ["mhsj_chat_zhenji"] = "冻住，不许走！",
}

generals.goblinlord = General:new(extension, "goblinlord", "evil", 6)
generals.goblinlord:addSkills { "yibao", "rulin", "ofl__kuangbao", "feisheng" }
generals.goblinlord.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["goblinlord"] = "哥布林领主",
  ["#goblinlord"] = "疑暴如麟",
  ["illustrator:goblinlord"] = "塞拉斯",
}

generals.goblin = General:new(extension, "goblin", "evil", 4)
generals.goblin:addSkills { "shiqiang", "lingruo" }
generals.goblin.headnote = "E1005于赤壁星空下契约！闪耀战姬们的魔法乱舞"
Fk:loadTranslationTable {
  ["goblin"] = "哥布林",
  ["#goblin"] = "残暴掳掠",
  ["illustrator:goblin"] = "塞拉斯",
}

generals.ofl4__godmachao = General:new(extension, "ofl4__godmachao", "god", 4)
generals.ofl4__godmachao:addSkills { "horse__tuanlian", "horse__jingji", "horse__kuangchi" }
generals.ofl4__godmachao.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["ofl4__godmachao"] = "神马超",
  ["#ofl4__godmachao"] = "赛马酱",
  ["illustrator:ofl4__godmachao"] = "塞拉斯",
}

local weapon__racing_horse = fk.CreateCard {
  name = "&weapon__racing_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  equip_skill = "#weapon__racing_horse_skill",
  on_uninstall = function(self, room, player)
    local mark = self:getMark("horse__jingji")
    room:setCardMark(self, "horse__jingji", 0)
    room:returnToGeneralPile({ mark })
    Weapon.onUninstall(self, room, player)
  end,
}
extension:loadCardSkels { weapon__racing_horse }
extension:addCardSpec("weapon__racing_horse")

local armor__racing_horse = fk.CreateCard {
  name = "&armor__racing_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
  equip_skill = "#armor__racing_horse_skill",
  on_uninstall = function(self, room, player)
    local mark = self:getMark("horse__jingji")
    room:setCardMark(self, "horse__jingji", 0)
    room:returnToGeneralPile({ mark })
    Armor.onUninstall(self, room, player)
  end,
}
extension:loadCardSkels { armor__racing_horse }
extension:addCardSpec("armor__racing_horse")

local offensive_horse__racing_horse = fk.CreateCard {
  name = "&offensive_horse__racing_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeOffensiveRide,
  equip_skill = "#offensive__racing_horse_skill",
  on_uninstall = function(self, room, player)
    local mark = self:getMark("horse__jingji")
    room:setCardMark(self, "horse__jingji", 0)
    room:returnToGeneralPile({ mark })
    OffensiveRide.onUninstall(self, room, player)
  end,
}
extension:loadCardSkels { offensive_horse__racing_horse }
extension:addCardSpec("offensive_horse__racing_horse")

local defensive_horse__racing_horse = fk.CreateCard {
  name = "&defensive_horse__racing_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeDefensiveRide,
  equip_skill = "#defensive__racing_horse_skill",
  on_uninstall = function(self, room, player)
    local mark = self:getMark("horse__jingji")
    room:setCardMark(self, "horse__jingji", 0)
    room:returnToGeneralPile({ mark })
    DefensiveRide.onUninstall(self, room, player)
  end,
}
extension:loadCardSkels { defensive_horse__racing_horse }
extension:addCardSpec("defensive_horse__racing_horse")

local treasure__racing_horse = fk.CreateCard {
  name = "&treasure__racing_horse",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#treasure__racing_horse_skill",
  on_uninstall = function(self, room, player)
    local mark = self:getMark("horse__jingji")
    room:setCardMark(self, "horse__jingji", 0)
    room:returnToGeneralPile({ mark })
    Treasure.onUninstall(self, room, player)
  end,
}
extension:loadCardSkels { treasure__racing_horse }
extension:addCardSpec("treasure__racing_horse")
Fk:loadTranslationTable {
  ["weapon__racing_horse"] = "赛马",
  ["armor__racing_horse"] = "赛马",
  ["offensive_horse__racing_horse"] = "赛马",
  ["defensive_horse__racing_horse"] = "赛马",
  ["treasure__racing_horse"] = "赛马",
  [":weapon__racing_horse"] = "锁定技，你与其他角色的距离-1，其他角色与你的距离+1。",
  [":armor__racing_horse"] = "锁定技，你与其他角色的距离-1，其他角色与你的距离+1。",
  [":offensive_horse__racing_horse"] = "锁定技，你与其他角色的距离-1，其他角色与你的距离+1。",
  [":defensive_horse__racing_horse"] = "锁定技，你与其他角色的距离-1，其他角色与你的距离+1。",
  [":treasure__racing_horse"] = "锁定技，你与其他角色的距离-1，其他角色与你的距离+1。",
}

generals.zhuahuangfeidianchan = General:new(extension, "zhuahuangfeidianchan", "wei", 3, 3, General.Female)
generals.zhuahuangfeidianchan:addSkills { "horse__feidian", "horse__xianxing", "horse__jipao" }
generals.zhuahuangfeidianchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["zhuahuangfeidianchan"] = "爪黄·飞电",
  ["#zhuahuangfeidianchan"] = "赛马酱",
  ["illustrator:zhuahuangfeidianchan"] = "塞拉斯",
}

generals.diluchan = General:new(extension, "diluchan", "shu", 3, 3, General.Female)
generals.diluchan:addSkills { "horse__dilu", "horse__boxing", "horse__jipao" }
generals.diluchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["diluchan"] = "的卢·黛露",
  ["#diluchan"] = "赛马酱",
  ["illustrator:diluchan"] = "塞拉斯",
}

generals.chituchan = General:new(extension, "chituchan", "qun", 4, 4, General.Female)
generals.chituchan:addSkills { "horse__chitu", "horse__aozhan", "horse__jipao" }
generals.chituchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["chituchan"] = "赤·燎原",
  ["#chituchan"] = "赛马酱",
  ["illustrator:chituchan"] = "塞拉斯",
}

generals.dayuanchan = General:new(extension, "dayuanchan", "qun", 4, 4, General.Female)
generals.dayuanchan:addSkills { "horse__dayuan", "horse__tianwu", "horse__jipao" }
generals.dayuanchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["dayuanchan"] = "菲尔瓦娜·赤霞",
  ["#dayuanchan"] = "赛马酱",
  ["illustrator:dayuanchan"] = "绘绘子酱",
}

generals.hualiuchan = General:new(extension, "hualiuchan", "wei", 3, 3, General.Female)
generals.hualiuchan:addSkills { "horse__hualiu", "horse__diansheng", "horse__jipao" }
generals.hualiuchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["hualiuchan"] = "骅骝·璆琳",
  ["#hualiuchan"] = "赛马酱",
  ["illustrator:hualiuchan"] = "绘绘子酱",
}

generals.jueyingchan = General:new(extension, "jueyingchan", "wei", 4, 4, General.Female)
generals.jueyingchan:addSkills { "horse__jueying", "horse__xuneng", "horse__jipao" }
generals.jueyingchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["jueyingchan"] = "绝影·婕瑛",
  ["#jueyingchan"] = "赛马酱",
  ["illustrator:jueyingchan"] = "塞拉斯",
}

generals.zixingchan = General:new(extension, "zixingchan", "wei", 3, 3, General.Female)
generals.zixingchan:addSkills { "horse__zixing", "horse__zhiyin", "horse__jipao" }
generals.zixingchan.headnote = "E13001马年限定礼盒"
Fk:loadTranslationTable {
  ["zixingchan"] = "紫骍·子建",
  ["#zixingchan"] = "赛马酱",
  ["illustrator:zixingchan"] = "塞拉斯",
}

generals.ofl5__godmachao = General:new(extension, "ofl5__godmachao", "god", 4)
generals.ofl5__godmachao:addSkills { "kulian", "lema", "chaoxuan", "wandou" }
generals.ofl5__godmachao.headnote = "E0056马年珍藏礼盒（酷乐潮玩版）"
Fk:loadTranslationTable {
  ["ofl5__godmachao"] = "神马超",
  ["#ofl5__godmachao"] = "赛马神",
  ["illustrator:ofl5__godmachao"] = "塞拉斯",
}

generals.mrss__sunshangxiang = General:new(extension, "mrss__sunshangxiang", "wu", 3, 3, General.Female)
generals.mrss__sunshangxiang:addSkills { "ex__jieyin", "xiaoji", "sunshangxiang__xuneng" }
generals.mrss__sunshangxiang.headnote = "E40001全武将狂潮"
Fk:loadTranslationTable {
  ["mrss__sunshangxiang"] = "孙尚香",
  ["#mrss__sunshangxiang"] = "弓腰姬",
  ["cv:mrss__sunshangxiang"] = "虫虫",
  ["illustrator:mrss__sunshangxiang"] = "Thinking",
}

generals.mrss2__sunshangxiang = General:new(extension, "mrss2__sunshangxiang", "wu", 4, 4, General.Female)
generals.mrss2__sunshangxiang:addSkills { "mrss__lingyue", "mrss__xiaoying", "mrss__guangsuo", "mrss__chongqi" }
generals.mrss2__sunshangxiang.headnote = "E40001全武将狂潮"
generals.mrss2__sunshangxiang.hidden = true
Fk:loadTranslationTable {
  ["mrss2__sunshangxiang"] = "孙尚香",
  ["#mrss2__sunshangxiang"] = "未来战士",
  ["illustrator:mrss2__sunshangxiang"] = "小罗没想好",

  ["mrss_chat_sunshangxiang"] = "让你飞起来~",
}

generals.mrss__zhaoyun = General:new(extension, "mrss__zhaoyun", "shu", 4)
generals.mrss__zhaoyun:addSkills { "longdan", "yajiao", "zhaoyun__xuneng" }
generals.mrss__zhaoyun.headnote = "E40001全武将狂潮"
Fk:loadTranslationTable {
  ["mrss__zhaoyun"] = "赵云",
  ["#mrss__zhaoyun"] = "虎威将军",
  ["illustrator:mrss__zhaoyun"] = "DH",
}

generals.mrss2__zhaoyun = General:new(extension, "mrss2__zhaoyun", "shu", 4)
generals.mrss2__zhaoyun:addSkills { "mrss__jietian", "mrss__hongshan", "mrss__chaozai" }
generals.mrss2__zhaoyun.headnote = "E40001全武将狂潮"
generals.mrss2__zhaoyun.hidden = true
Fk:loadTranslationTable {
  ["mrss2__zhaoyun"] = "赵云",
  ["#mrss2__zhaoyun"] = "未来战士",
  ["illustrator:mrss2__zhaoyun"] = "小罗没想好",

  ["mrss_chat_zhaoyun"] = "云大怒，遂一“枪”射杀其于马下。",
}

generals.mrss__yanliangwenchou = General:new(extension, "mrss__yanliangwenchou", "qun", 4)
generals.mrss__yanliangwenchou:addSkills { "m_ex__shuangxiong", "yanliangwenchou__xuneng" }
generals.mrss__yanliangwenchou.headnote = "E40001全武将狂潮"
Fk:loadTranslationTable {
  ["mrss__yanliangwenchou"] = "颜良文丑",
  ["#mrss__yanliangwenchou"] = "虎狼兄弟",
  ["illustrator:mrss__yanliangwenchou"] = "凝聚永恒",
}

generals.mrss2__yanliangwenchou = General:new(extension, "mrss2__yanliangwenchou", "qun", 4)
generals.mrss2__yanliangwenchou:addSkills { "mrss__shuangmo", "mrss__anyu", "mrss__cipao" }
generals.mrss2__yanliangwenchou.headnote = "E40001全武将狂潮"
generals.mrss2__yanliangwenchou.hidden = true
Fk:loadTranslationTable {
  ["mrss2__yanliangwenchou"] = "颜良文丑",
  ["#mrss2__yanliangwenchou"] = "未来战士",
  ["illustrator:mrss2__yanliangwenchou"] = "荆芥",

  ["mrss_chat_yanliangwenchou"] = "For the emp...袁神！",
}

generals.mrss__xiahoudun = General:new(extension, "mrss__xiahoudun", "wei", 4)
generals.mrss__xiahoudun:addSkills { "ex__ganglie", "m_ex__qingjian", "xiahoudun__xuneng" }
generals.mrss__xiahoudun.headnote = "E40001全武将狂潮"
Fk:loadTranslationTable {
  ["mrss__xiahoudun"] = "夏侯惇",
  ["#mrss__xiahoudun"] = "独眼的罗刹",
  ["illustrator:mrss__xiahoudun"] = "DH",
}

generals.mrss2__xiahoudun = General:new(extension, "mrss2__xiahoudun", "wei", 5)
generals.mrss2__xiahoudun:addSkills { "mrss__yishi", "mrss__jiyan", "mrss__chaopin" }
generals.mrss2__xiahoudun.headnote = "E40001全武将狂潮"
generals.mrss2__xiahoudun.hidden = true
Fk:loadTranslationTable {
  ["mrss2__xiahoudun"] = "夏侯惇",
  ["#mrss2__xiahoudun"] = "未来战士",
  ["illustrator:mrss2__xiahoudun"] = "荆芥",

  ["mrss_chat_xiahoudun"] = "我需要你的衣服、靴子，还有摩托。",
}

generals.mrss__duyu = General:new(extension, "mrss__duyu", "jin", 4)
generals.mrss__duyu:addSkills { "sanchen", "zhaotao", "duyu__xuneng" }
generals.mrss__duyu.headnote = "E40001全武将狂潮"
Fk:loadTranslationTable {
  ["mrss__duyu"] = "杜预",
  ["#mrss__duyu"] = "文成武德",
  ["designer:mrss__duyu"] = "张浩",
  ["illustrator:mrss__duyu"] = "君桓文化",
}

generals.mrss2__duyu = General:new(extension, "mrss2__duyu", "jin", 4)
generals.mrss2__duyu:addSkills { "mrss__zhixie", "mrss__chaodao", "mrss__chonggou" }
generals.mrss2__duyu.headnote = "E40001全武将狂潮"
generals.mrss2__duyu.hidden = true
Fk:loadTranslationTable {
  ["mrss2__duyu"] = "杜预",
  ["#mrss2__duyu"] = "未来战士",
  ["illustrator:mrss2__duyu"] = "小罗没想好",

  ["mrss_chat_duyu"] = "这里也有那个黄衣服的光头吗……",
}

generals.ofl__liuhui = General:new(extension, "ofl__liuhui", "qun", 4)
generals.ofl__liuhui:addSkills { "ofl__jieshu", "ofl__geyuan", "ofl__gusuan" }
generals.ofl__liuhui.headnote = "G3003精装谋武将（一将成名版）"
Fk:loadTranslationTable {
  ["ofl__liuhui"] = "刘徽",
  ["#ofl__liuhui"] = "周天古率",
  ["illustrator:ofl__liuhui"] = "AI",
}

generals.ofl2__chengyu = General:new(extension, "ofl2__chengyu", "wei", 3)
generals.ofl2__chengyu:addSkills { "ofl__shizha", "ofl__gaojian" }
generals.ofl2__chengyu.headnote = "G3003精装谋武将（一将成名版）"
Fk:loadTranslationTable {
  ["ofl2__chengyu"] = "谋程昱",
  ["#ofl2__chengyu"] = "沐风知秋",
  ["illustrator:ofl2__chengyu"] = "DOBA",

  ["~ofl2__chengyu"] = "大江映火，看透这红尘又如何？",
}

generals.ofl__luji = General:new(extension, "ofl__luji", "wu", 3)
generals.ofl__luji:addSkills { "ofl__gailan", "fennu", "zelie" }
generals.ofl__luji.headnote = "G3004精装谋武将（OL版）"
Fk:loadTranslationTable {
  ["ofl__luji"] = "族陆绩",
  ["#ofl__luji"] = "探赜执道",
  ["illustrator:ofl__luji"] = "",

  ["$fennu_ofl__luji1"] = "此心自有凌霄羽，岂因位卑而无为。",
  ["$fennu_ofl__luji2"] = "君子以自强不息，岂因路远而止行。",
  ["$zelie_ofl__luji1"] = "颂彼嘉树，独立不迁，生彼淮南，泽润一方。",
  ["$zelie_ofl__luji2"] = "馨香盈袖，路远致之。赤子寸心，烈烈如辉。",
  ["~ofl__luji"] = "六十载后，海晏河清，恨不及见也……",
}

generals.lishimin = General:new(extension, "lishimin", "qun", 4)
generals.lishimin:addSkills { "pozhen", "taoge", "zhenguan" }
generals.lishimin.headnote = "E4007天策名将精选集"
Fk:loadTranslationTable {
  ["lishimin"] = "李世民",
  ["#lishimin"] = "天策上将",
  ["illustrator:lishimin"] = "鬼画府",
}

generals.ofl_ex2__ganning = General:new(extension, "ofl_ex2__ganning", "wu", 4)
generals.ofl_ex2__ganning:addSkills { "ofl_ex2__qixi", "fenwei" }
generals.ofl_ex2__ganning.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__ganning"] = "界甘宁",
  ["#ofl_ex2__ganning"] = "锦帆游侠",
  ["illustrator:ofl_ex2__ganning"] = "魔奇士",

  ["~ofl_ex2__ganning"] = "嘿！江东汉子，誓死不降！",
}

generals.ofl_ex2__yijik = General:new(extension, "ofl_ex2__yijik", "shu", 3)
generals.ofl_ex2__yijik:addSkills { "jijie", "ofl__jiyuan" }
generals.ofl_ex2__yijik.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__yijik"] = "界伊籍",
  ["#ofl_ex2__yijik"] = "礼仁同渡",
  ["illustrator:ofl_ex2__yijik"] = "凝聚永恒",

  ["~ofl_ex2__yijik"] = "将军仁厚之君，籍助之无悔……",
}

generals.ofl_ex2__taishici = General:new(extension, "ofl_ex2__taishici", "wu", 4)
generals.ofl_ex2__taishici:addSkills { "ofl_ex2__tianyi", "ofl_ex2__dulie" }
generals.ofl_ex2__taishici.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__taishici"] = "界太史慈",
  ["#ofl_ex2__taishici"] = "笃烈之士",
  ["illustrator:ofl_ex2__taishici"] = "鬼画府",

  ["~ofl_ex2__taishici"] = "竟以伏兵诈吾，可恨呐！",
}

generals.ofl_ex2__lusu = General:new(extension, "ofl_ex2__lusu", "wu", 3)
generals.ofl_ex2__lusu:addSkills { "ofl_ex2__haoshi", "ofl_ex2__dimeng" }
generals.ofl_ex2__lusu.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__lusu"] = "界鲁肃",
  ["#ofl_ex2__lusu"] = "独断的外交家",
  ["illustrator:ofl_ex2__lusu"] = "黯荧岛",

  ["~ofl_ex2__lusu"] = "将军虽神武命世，未必是曹操之敌……",
}

generals.ofl_ex2__jiaxu = General:new(extension, "ofl_ex2__jiaxu", "qun", 3)
generals.ofl_ex2__jiaxu:addSkills { "ofl_ex2__wansha", "ofl_ex2__weimu", "luanwu" }
generals.ofl_ex2__jiaxu.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__jiaxu"] = "界贾诩",
  ["#ofl_ex2__jiaxu"] = "冷酷的毒士",
  ["illustrator:ofl_ex2__jiaxu"] = "biou09",

  ["$luanwu_ofl_ex2__jiaxu1"] = "愚蠢的凡人，自相残杀吧！",
  ["$luanwu_ofl_ex2__jiaxu2"] = "我自冷眼看世界，毋问天下是与非。",
  ["$luanwu_ofl_ex2__jiaxu3"] = "乱世之中，强者恒强。",
  ["$luanwu_ofl_ex2__jiaxu4"] = "孰是孰非？哼哼，决于汝还有何用？",
  ["~ofl_ex2__jiaxu"] = "终究没能在乱世……善终……",
}

generals.ofl_ex2__zhanghe = General:new(extension, "ofl_ex2__zhanghe", "wei", 4)
generals.ofl_ex2__zhanghe:addSkills { "ofl_ex2__qiaobian", "ofl_ex2__xianji" }
generals.ofl_ex2__zhanghe.headnote = "G3006精装标准版"
Fk:loadTranslationTable {
  ["ofl_ex2__zhanghe"] = "界张郃",
  ["#ofl_ex2__zhanghe"] = "料敌机先",
  ["illustrator:ofl_ex2__zhanghe"] = "秋呆呆",

  ["~ofl_ex2__zhanghe"] = "周虑半生，却因一时鲁莽所害。",
}

generals.ofl__godsunquan = General:new(extension, "ofl__godsunquan", "evil", 6)
generals.ofl__godsunquan.subkingdom = "god"
generals.ofl__godsunquan:addSkills { "ofl__sibian", "ofl__qihua", "ofl__due" }
generals.ofl__godsunquan.headnote = "E15002至尊一念神魔"
Fk:loadTranslationTable {
  ["ofl__godsunquan"] = "魔神孙权",
  ["#ofl__godsunquan"] = "一念神魔",
  ["illustrator:ofl__godsunquan"] = "曲夜雀",
}

generals.ofl_le__godsunquan = General:new(extension, "ofl_le__godsunquan", "god", 10)
generals.ofl_le__godsunquan:addSkills { "ofl__shenjiang", "ofl__shengshou", "ofl__shifeng" }
generals.ofl_le__godsunquan.headnote = "E15002至尊一念神魔"
generals.ofl_le__godsunquan.hidden = true
Fk:loadTranslationTable {
  ["ofl_le__godsunquan"] = "神孙权",
  ["#ofl_le__godsunquan"] = "神权帝胄",
  ["illustrator:ofl_le__godsunquan"] = "曲夜雀",
}

generals.ofl_dle__godsunquan = General:new(extension, "ofl_dle__godsunquan", "evil", 3)
generals.ofl_dle__godsunquan:addSkills { "ofl__mobian", "ofl__yanshi", "ofl__poyu" }
generals.ofl_dle__godsunquan.headnote = "E15002至尊一念神魔"
generals.ofl_dle__godsunquan.hidden = true
Fk:loadTranslationTable {
  ["ofl_dle__godsunquan"] = "魔孙权",
  ["#ofl_dle__godsunquan"] = "魔睨东吴",
  ["illustrator:ofl_dle__godsunquan"] = "曲夜雀",
}

generals.ofl__baiqi = General:new(extension, "ofl__baiqi", "qin", 5)
generals.ofl__baiqi:addSkills { "ofl__wuan", "ofl__shashen" }
generals.ofl__baiqi.headnote = "E4009百战猛将精选集2"
Fk:loadTranslationTable {
  ["ofl__baiqi"] = "白起",
  ["#ofl__baiqi"] = "大良造",
  ["illustrator:ofl__baiqi"] = "成都凝聚永恒",
}

generals.yangyuhuan = General:new(extension, "yangyuhuan", "qun", 3, 3, General.Female)
generals.yangyuhuan:addSkills { "yichuan", "xiuhua" }
generals.yangyuhuan.headnote = "E4010芳华女将精选集3"
Fk:loadTranslationTable {
  ["yangyuhuan"] = "杨玉环",
  ["#yangyuhuan"] = "贵妃醉酒",
  ["illustrator:yangyuhuan"] = "成都凝聚永恒",
}

generals.ofl__yingzheng = General:new(extension, "ofl__yingzheng", "qin", 4)
generals.ofl__yingzheng:addSkills { "wanshi", "huangdi", "liuhe" }
generals.ofl__yingzheng.headnote = "E4010天策名将精选集2"
Fk:loadTranslationTable {
  ["ofl__yingzheng"] = "嬴政",
  ["#ofl__yingzheng"] = "秦始皇",
  ["illustrator:ofl__yingzheng"] = "凝聚永恒",
}

generals.huamulan = General:new(extension, "huamulan", "qun", 4, 4, General.Female)
generals.huamulan:addSkills { "rongbian", "liezhan", "tijun" }
generals.huamulan.headnote = "E4011芳华女将精选集5"
Fk:loadTranslationTable {
  ["huamulan"] = "花木兰",
  ["#huamulan"] = "孝烈巾帼",
  ["illustrator:huamulan"] = "凝聚永恒",
}

generals.ofl2__caoren = General:new(extension, "ofl2__caoren", "wei", 4)
generals.ofl2__caoren:addSkills { "ofl__youyu", "ofl2__lizhen" }
generals.ofl2__caoren.headnote = "G3009精装玩法合集"
Fk:loadTranslationTable {
  ["ofl2__caoren"] = "曹仁",
  ["#ofl2__caoren"] = "空城伏击",
  ["illustrator:ofl2__caoren"] = "瞌睡一休",
}

generals.ofl__niujin = General:new(extension, "ofl__niujin", "wei", 4)
generals.ofl__niujin:addSkills { "ofl__chongwei", "ofl__zhenrui" }
generals.ofl__niujin.headnote = "G3009精装玩法合集"
Fk:loadTranslationTable {
  ["ofl__niujin"] = "牛金",
  ["#ofl__niujin"] = "奋身破围",
  ["illustrator:ofl__niujin"] = "F.源",
}

generals.ofl__dingfeng = General:new(extension, "ofl__dingfeng", "wu", 4)
generals.ofl__dingfeng:addSkills { "ofl__xianwei", "ofl__xunfeng" }
generals.ofl__dingfeng.headnote = "G3009精装玩法合集"
Fk:loadTranslationTable {
  ["ofl__dingfeng"] = "丁奉",
  ["#ofl__dingfeng"] = "诱敌入围",
  ["illustrator:ofl__dingfeng"] = "魔奇士",
}

generals.ofl5__zhouyu = General:new(extension, "ofl5__zhouyu", "wu", 3)
generals.ofl5__zhouyu:addSkills { "ofl__shiqu", "ofl__fengzhi" }
generals.ofl5__zhouyu.headnote = "G3009精装玩法合集"
Fk:loadTranslationTable {
  ["ofl5__zhouyu"] = "周瑜",
  ["#ofl5__zhouyu"] = "直取南郡",
}

generals.ofl_le__godjiangwei = General:new(extension, "ofl_le__godjiangwei", "god", 4)
generals.ofl_le__godjiangwei:addSkills { "ofl__fenzhi", "ofl__jiucheng", "ofl__ranjin" }
generals.ofl_le__godjiangwei.headnote = "E0058神魔乱斗"
Fk:loadTranslationTable {
  ["ofl_le__godjiangwei"] = "神姜维",
  ["#ofl_le__godjiangwei"] = "残阳泣血",
  ["illustrator:ofl_le__godjiangwei"] = "丝葱",
}

generals.ofl_dle__godjiangwei = General:new(extension, "ofl_dle__godjiangwei", "evil", 4)
generals.ofl_dle__godjiangwei:addSkills { "ofl__yanzhi", "ofl__jiusheng", "ofl__hunjin" }
generals.ofl_dle__godjiangwei.headnote = "E0058神魔乱斗"
Fk:loadTranslationTable {
  ["ofl_dle__godjiangwei"] = "魔姜维",
  ["#ofl_dle__godjiangwei"] = "残魂噬血",
  ["illustrator:ofl_dle__godjiangwei"] = "小罗没想好",
}

generals.ofl__dengai = General:new(extension, "ofl__dengai", "wei", 4)
generals.ofl__dengai:addSkills { "ofl_shi__tuntian", "ofl_shi__zaoxian", "ofl_shi__jixi" }
generals.ofl__dengai.headnote = "E14002全武将旗舰（移动版）"
Fk:loadTranslationTable {
  ["ofl__dengai"] = "势邓艾",
  ["#ofl__dengai"] = "勇气陵云",
  ["illustrator:ofl__dengai"] = "凝聚永恒",
}

generals.xiahoulan = General:new(extension, "xiahoulan", "shu", 3, 3, General.Female)
generals.xiahoulan:addSkills { "xunjix", "shuangfeng" }
generals.xiahoulan.headnote = "E0059暗金典藏版"
Fk:loadTranslationTable {
  ["xiahoulan"] = "夏侯岚",
  ["#xiahoulan"] = "不驯巾帼",
  ["illustrator:xiahoulan"] = "琛·美弟奇",
}

generals.wuzhao = General:new(extension, "wuzhao", "qun", 3, 3, General.Female)
generals.wuzhao:addSkills { "ersheng", "linchao", "nvdi" }
generals.wuzhao.headnote = "E4015芳华女将精选集6"
Fk:loadTranslationTable {
  ["wuzhao"] = "武曌",
  ["#wuzhao"] = "则天顺圣皇后",
  ["illustrator:wuzhao"] = "凝聚永恒",
}

generals.temujin = General:new(extension, "temujin", "qun", 4)
generals.temujin:addSkills { "tianjiao", "haozheng", "tonghe" }
generals.temujin.headnote = "E4014天策名将精选集3"
generals.temujin.endnote = "<font color='red'>不要反馈关于此武将的任何问题</font>"
Fk:loadTranslationTable {
  ["temujin"] = "铁木真",
  ["#temujin"] = "成吉思汗",
  ["illustrator:temujin"] = "鬼画府",
}

generals.ofl__caomao = General:new(extension, "ofl__caomao", "wei", 3)
generals.ofl__caomao:addSkills { "ofl__qianlong", "ofl__weitong" }
generals.ofl__caomao.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__caomao"] = "曹髦",
  ["#ofl__caomao"] = "向死存魏",
  ["illustrator:ofl__caomao"] = "云涯",

  ["$juejin_ofl__caomao1"] = "击鼓抒吾忿，登辇出云龙！",
  ["$juejin_ofl__caomao2"] = "陵台决死志，拔剑诛乱臣！",
  ["~ofl__caomao"] = "司马昭！朕宁舍身一死，以坐汝弑君之名！",
}

generals.ofl__simazhao = General:new(extension, "ofl__simazhao", "wei", 3)
generals.ofl__simazhao:addSkills { "ofl__qiantun", "ofl__xiezheng", "ofl__weisi" }
generals.ofl__simazhao.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__simazhao"] = "司马昭",
  ["#ofl__simazhao"] = "独襖吞天",
  ["illustrator:ofl__simazhao"] = "黯荧岛",

  ["~ofl__simazhao"] = "锋芒毕露，野心昭彰，竟有此果……",
}

generals.ofl6__godmachao = General:new(extension, "ofl6__godmachao", "god", 4)
generals.ofl6__godmachao:addSkills { "ofl__yuli", "ofl__tingwei", "ofl__jimie" }
generals.ofl6__godmachao.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl6__godmachao"] = "神马超",
  ["#ofl6__godmachao"] = "势震九天",
  --["illustrator:ofl6__godmachao"] = "",
}

generals.ofl__chengjiw = General:new(extension, "ofl__chengjiw", "wei", 4)
generals.ofl__chengjiw:addSkills { "ofl__kuangli", "ofl__xiongsi" }
generals.ofl__chengjiw.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__chengjiw"] = "成济",
  ["#ofl__chengjiw"] = "劣犬良弓",
  ["illustrator:ofl__chengjiw"] = "凝聚永恒",
}

generals.ofl__simazhou = General:new(extension, "ofl__simazhou", "wei", 4)
generals.ofl__simazhou:addSkills { "ofl__bifeng", "ofl__suwang" }
generals.ofl__simazhou.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__simazhou"] = "司马伷",
  ["#ofl__simazhou"] = "恭温克己",
  ["illustrator:ofl__simazhou"] = "zoo",
}

generals.ofl__guanqiujian = General:new(extension, "ofl__guanqiujian", "wei", 4)
generals.ofl__guanqiujian:addSkills { "ofl__cuizhen", "ofl__kuili" }
generals.ofl__guanqiujian.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__guanqiujian"] = "毌丘俭",
  ["#ofl__guanqiujian"] = "才识拔干",
  ["illustrator:ofl__guanqiujian"] = "猎枭",
}

generals.ofl__simafu = General:new(extension, "ofl__simafu", "wei", 3)
generals.ofl__simafu:addSkills { "ofl__panxiang", "ofl__chenjie" }
generals.ofl__simafu.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__simafu"] = "司马孚",
  ["#ofl__simafu"] = "徒难夷惠",
  ["illustrator:ofl__simafu"] = "漫想族",
}

generals.ofl__jiachong = General:new(extension, "ofl__jiachong", "qun", 3)
generals.ofl__jiachong:addSkills { "ofl__beini", "ofl__dingfa" }
generals.ofl__jiachong.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__jiachong"] = "贾充",
  ["#ofl__jiachong"] = "凶凶踽行",
  ["illustrator:ofl__jiachong"] = "鬼画府",
}

generals.ofl__lizhaojiaobo = General:new(extension, "ofl__lizhaojiaobo", "wei", 4)
generals.ofl__lizhaojiaobo:addSkills { "ofl__zuoyou", "ofl__shishoul" }
generals.ofl__lizhaojiaobo.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl__lizhaojiaobo"] = "李昭焦伯",
  ["#ofl__lizhaojiaobo"] = "竭诚尽节",
  ["illustrator:ofl__lizhaojiaobo"] = "鬼画府",
}

generals.ofl2__wenqin = General:new(extension, "ofl2__wenqin", "wei", 4)
generals.ofl2__wenqin:addSkills { "ofl__beiming", "ofl__choumang" }
generals.ofl2__wenqin.headnote = "E4016宗师龙血玄黄"
Fk:loadTranslationTable {
  ["ofl2__wenqin"] = "文钦",
  ["#ofl2__wenqin"] = "淮山骄腕",
  ["illustrator:ofl2__wenqin"] = "错落宇宙",
}

generals.xiangyu = General:new(extension, "xiangyu", "qun", 5)
generals.xiangyu:addSkills { "gaishi", "fuqin", "yinghao" }
generals.xiangyu.headnote = "E4017天策名将精选集4"
Fk:loadTranslationTable {
  ["xiangyu"] = "项羽",
  ["#xiangyu"] = "西楚霸王",
  ["illustrator:xiangyu"] = "游卡",
}

generals.shangguanwaner = General:new(extension, "shangguanwaner", "qun", 3, 3, General.Female)
generals.shangguanwaner:addSkills { "ofl2__caishi", "culv" }
generals.shangguanwaner.headnote = "E4018芳华女将精选集7"
Fk:loadTranslationTable {
  ["shangguanwaner"] = "上官婉儿",
  ["#shangguanwaner"] = "天性韶警",
  ["illustrator:shangguanwaner"] = "鬼画府",
}

generals.ofl2__goddiaochan = General:new(extension, "ofl2__goddiaochan", "god", 3, 3, General.Female)
generals.ofl2__goddiaochan:addSkills { "youmi", "bomingd", "jihuod", "hunmi" }
generals.ofl2__goddiaochan.headnote = "E13002全武将珍藏-欲界非天（限定版）"
Fk:loadTranslationTable {
  ["ofl2__goddiaochan"] = "神貂蝉",
  ["#ofl2__goddiaochan"] = "欲界非天",
  ["illustrator:ofl2__goddiaochan"] = "张油菜",
}

generals.ofl2__dengai = General:new(extension, "ofl2__dengai", "wei", 4)
generals.ofl2__dengai:addSkills { "ofl_shi2__tuntian", "ofl_shi2__zaoxian", "ofl_shi2__jixi" }
generals.ofl2__dengai.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl2__dengai"] = "势邓艾",
  ["#ofl2__dengai"] = "勇气陵云",
  ["illustrator:ofl2__dengai"] = "潘潘",

  ["!ofl2__dengai"] = "灭蜀皆我之力，自当受优厚之赏。",
  ["~ofl2__dengai"] = "冤枉，冤枉啊……",
}

generals.ofl__yuji = General:new(extension, "ofl__yuji", "qun", 3)
generals.ofl__yuji:addSkills { "ofl_shi__fujiy", "ofl_shi__daozhuan" }
generals.ofl__yuji.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__yuji"] = "势于吉",
  ["#ofl__yuji"] = "夙仙望道",
  ["illustrator:ofl__yuji"] = "豆包",

  ["!ofl__yuji"] = "不出言，与道同，阴阳相覆天所封。",
  ["~ofl__yuji"] = "子思其意无邪倾，积德累行道自成。",
}

generals.ofl__lougui = General:new(extension, "ofl__lougui", "wei", 3)
generals.ofl__lougui:addSkills { "ofl_shi__guansha", "ofl_shi__jiyul" }
generals.ofl__lougui.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__lougui"] = "势娄圭",
  ["#ofl__lougui"] = "一日之寒",
  ["illustrator:ofl__lougui"] = "",
}

generals.ofl__sunshaow = General:new(extension, "ofl__sunshaow", "wu", 4)
generals.ofl__sunshaow:addSkills { "ofl_shi__ganjue", "ofl_shi__zhujis" }
generals.ofl__sunshaow.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__sunshaow"] = "势孙韶",
  ["#ofl__sunshaow"] = "明敌御疆",
  ["illustrator:ofl__sunshaow"] = "",

  ["~ofl__sunshaow"] = "若天予寿，臣复为至尊镇边百载。",
}

generals.ofl__xiahoushang = General:new(extension, "ofl__xiahoushang", "wei", 4)
generals.ofl__xiahoushang:addSkills { "ofl_shi__tanfeng" }
generals.ofl__xiahoushang.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__xiahoushang"] = "势夏侯尚",
  ["#ofl__xiahoushang"] = "魏胤前驱",
  ["illustrator:ofl__xiahoushang"] = "",

  ["~ofl__xiahoushang"] = "",
}

generals.ofl__yanghong = General:new(extension, "ofl__yanghong", "qun", 3)
generals.ofl__yanghong:addSkills { "ofl_shi__jianji", "ofl_shi__yuanmo" }
generals.ofl__yanghong.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__yanghong"] = "势杨弘",
  ["#ofl__yanghong"] = "柔迩驭远",
  ["illustrator:ofl__yanghong"] = "",

  ["~ofl__yanghong"] = "功亏一篑，天意弄人啊。",
}

generals.ofl__taishici = General:new(extension, "ofl__taishici", "wu", 4)
generals.ofl__taishici:addSkills { "ofl_shi__hanzhan", "ofl_shi__zhanlie", "ofl_shi__zhenfeng" }
generals.ofl__taishici.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__taishici"] = "势太史慈",
  ["#ofl__taishici"] = "志踏天阶",
  ["illustrator:ofl__taishici"] = "铁杵",

  ["~ofl__taishici"] = "",
}

generals.ofl__chendao = General:new(extension, "ofl__chendao", "shu", 4)
generals.ofl__chendao:addSkills { "ofl_shi__wangliec", "ofl_shi__hongyic" }
generals.ofl__chendao.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__chendao"] = "势陈到",
  ["#ofl__chendao"] = "白毦督",
  ["illustrator:ofl__chendao"] = "",

  ["~ofl__chendao"] = "",
}

generals.ofl__tianfeng = General:new(extension, "ofl__tianfeng", "qun", 3)
generals.ofl__tianfeng:addSkills { "ofl_shi__ganggeng", "ofl_shi__sijian" }
generals.ofl__tianfeng.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__tianfeng"] = "势田丰",
  ["#ofl__tianfeng"] = "河北瑰杰",
  ["illustrator:ofl__tianfeng"] = "",
}

generals.ofl__guoyuan = General:new(extension, "ofl__guoyuan", "wei", 3)
generals.ofl__guoyuan:addSkills { "ofl_shi__qingdao", "ofl_shi__xiugeng", "ofl_shi__chenshe" }
generals.ofl__guoyuan.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__guoyuan"] = "势国渊",
  ["#ofl__guoyuan"] = "清介有守",
  ["illustrator:ofl__guoyuan"] = "鬼画府",

  ["!ofl__guoyuan"] = "屯田建功，为国效微薄之力。",
  ["~ofl__guoyuan"] = "咳咳，我命将终，所幸无有所憾。",
}

generals.ofl__wangchang = General:new(extension, "ofl__wangchang", "wei", 3)
generals.ofl__wangchang:addSkills { "ofl_shi__kaiji", "ofl_shi__shepan" }
generals.ofl__wangchang.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__wangchang"] = "势王昶",
  ["#ofl__wangchang"] = "识度良臣",
  ["illustrator:ofl__wangchang"] = "",

  ["~ofl__wangchang"] = "",
}

generals.ofl__chengpu = General:new(extension, "ofl__chengpu", "wu", 4)
generals.ofl__chengpu:addSkills { "ofl__duzuo", "ofl__bihan" }
generals.ofl__chengpu.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__chengpu"] = "势程普",
  ["#ofl__chengpu"] = "焚乌荡寇",
  ["illustrator:ofl__chengpu"] = "彭宇",

  ["~ofl__chengpu"] = "忠心佐三朝，今日便要瞑目了……",
}

generals.ofl__weiyan = General:new(extension, "ofl__weiyan", "shu", 4)
generals.ofl__weiyan:addSkills { "ofl__zhuangshi", "ofl__yinzhan", "ofl__zhongao" }
generals.ofl__weiyan.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__weiyan"] = "势魏延",
  ["#ofl__weiyan"] = "豪吞江河",
  ["illustrator:ofl__weiyan"] = "张克",

  ["$ol_ex__kuanggu_ofl__weiyan1"] = "假贼兵犯汉中，正为我口之食。",
  ["$ol_ex__kuanggu_ofl__weiyan2"] = "千军已为粪壤，何妨添尔一人？",
  ["!ofl__weiyan"] = "壮誓绝非虚言，当有此胜为证！",
  ["~ofl__weiyan"] = "延已生逢明主，又怎会壮志难酬……",
}

generals.ofl__dongzhao = General:new(extension, "ofl__dongzhao", "wei", 3)
generals.ofl__dongzhao:addSkills { "ofl_shi__miaolue", "ofl_shi__yingjia" }
generals.ofl__dongzhao.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__dongzhao"] = "势董昭",
  ["#ofl__dongzhao"] = "陈筹定势",
  ["illustrator:ofl__dongzhao"] = "豆包",

  ["~ofl__dongzhao"] = "为曹公助书方略，实昭之幸也……",
}

generals.ofl__pangxi = General:new(extension, "ofl__pangxi", "shu", 3)
generals.ofl__pangxi:addSkills { "ofl_shi__xuye", "ofl_shi__kuangxiang" }
generals.ofl__pangxi.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__pangxi"] = "势庞羲",
  ["#ofl__pangxi"] = "壁玉佐君",
  ["illustrator:ofl__pangxi"] = "潘潘",

  ["~ofl__pangxi"] = "刘备今朝得蜀，莫非天意使然？",
}

generals.ofl__huangzu = General:new(extension, "ofl__huangzu", "qun", 4)
generals.ofl__huangzu:addSkills { "ofl_shi__chizhang", "ofl_shi__duanyang" }
generals.ofl__huangzu.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__huangzu"] = "势黄祖",
  ["#ofl__huangzu"] = "守殁枭寒",
  ["illustrator:ofl__huangzu"] = "",
}

generals.ofl__zhangyan = General:new(extension, "ofl__zhangyan", "qun", 4)
generals.ofl__zhangyan:addSkills { "ofl_shi__feijing", "ofl_shi__xiaoge" }
generals.ofl__zhangyan.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__zhangyan"] = "势张燕",
  ["#ofl__zhangyan"] = "轻勇骇势",
  ["illustrator:ofl__zhangyan"] = "",
}

generals.ofl__chenzhis = General:new(extension, "ofl__chenzhis", "shu", 3)
generals.ofl__chenzhis:addSkills { "ofl_shi__quanchong", "ofl_shi__renxing" }
generals.ofl__chenzhis.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__chenzhis"] = "势陈祗",
  ["#ofl__chenzhis"] = "承指接竖",
  ["illustrator:ofl__chenzhis"] = "",
}

generals.ofl3__zhonghui = General:new(extension, "ofl3__zhonghui", "wei", 4)
generals.ofl3__zhonghui:addSkills { "ofl_shi__sizi", "ofl_shi__xiezhi", "ofl_shi__kechang" }
generals.ofl3__zhonghui.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl3__zhonghui"] = "势钟会",
  ["#ofl3__zhonghui"] = "荡蜚缴志",
  ["illustrator:ofl3__zhonghui"] = "太玄工作室",

  ["~ofl3__zhonghui"] = "心大志迂，吾有负钟氏门楣……",
}

generals.ofl__sunjun = General:new(extension, "ofl__sunjun", "wu", 3)
generals.ofl__sunjun:addSkills { "ofl_shi__xiongtus", "ofl_shi__xianshuai" }
generals.ofl__sunjun.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__sunjun"] = "势孙峻",
  ["#ofl__sunjun"] = "横逆自固",
  ["illustrator:ofl__sunjun"] = "",
}

generals.ofl2__sunchen = General:new(extension, "ofl2__sunchen", "wu", 4)
generals.ofl2__sunchen:addSkills { "ofl_shi__nigu", "ofl_shi__lulian" }
generals.ofl2__sunchen.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl2__sunchen"] = "势孙綝",
  ["#ofl2__sunchen"] = "凶竖盈溢",
  ["illustrator:ofl2__sunchen"] = "豆包",

  ["~ofl2__sunchen"] = "",
}

generals.ofl6__zhouyu = General:new(extension, "ofl6__zhouyu", "wu", 4)
generals.ofl6__zhouyu:addSkills { "ofl_shi__chiyun", "ofl_shi__yanhui", "ofl_shi__fentao", "ofl_shi__xiongzi" }
generals.ofl6__zhouyu.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl6__zhouyu"] = "势周瑜",
  ["#ofl6__zhouyu"] = "燎琰涤浪",
  ["illustrator:ofl6__zhouyu"] = "豆包",
}

generals.ofl__xiaoqiao = General:new(extension, "ofl__xiaoqiao", "wu", 3, 3, General.Female)
generals.ofl__xiaoqiao:addSkills { "ofl_shi__heyun", "yinhui" }
generals.ofl__xiaoqiao.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__xiaoqiao"] = "势小乔",
  ["#ofl__xiaoqiao"] = "衷音慰徨",
  --["illustrator:ofl__xiaoqiao"] = "",
}

generals.ofl2__xinxianying = General:new(extension, "ofl2__xinxianying", "wei", 3, 3, General.Female)
generals.ofl2__xinxianying:addSkills { "ofl_shi__jiejie", "ofl_shi__qingshix" }
generals.ofl2__xinxianying.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl2__xinxianying"] = "势辛宪英",
  ["#ofl2__xinxianying"] = "明鉴致节",
  ["illustrator:ofl2__xinxianying"] = "凝聚永恒",

  ["!ofl2__xinxianying"] = "察其人，知其志，而后乃预其事。",
  ["~ofl2__xinxianying"] = "哎，只怪我识人不清。",
}

generals.ofl__luyusheng = General:new(extension, "ofl__luyusheng", "wu", 3, 3, General.Female)
generals.ofl__luyusheng:addSkills { "ofl_shi__runwei", "ofl_shi__shuanghuai" }
generals.ofl__luyusheng.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__luyusheng"] = "势陆郁生",
  ["#ofl__luyusheng"] = "义姑",
  ["illustrator:ofl__luyusheng"] = "石蝉",
}

generals.ofl2__lusu = General:new(extension, "ofl2__lusu", "wu", 3)
generals.ofl2__lusu:addSkills { "ofl_shi__haoshi", "ofl_shi__dimeng" }
generals.ofl2__lusu.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl2__lusu"] = "势鲁肃",
  ["#ofl2__lusu"] = "廓开大计",
  ["illustrator:ofl2__lusu"] = "",

  ["~ofl2__lusu"] = "",
}

generals.ofl__huanjie = General:new(extension, "ofl__huanjie", "wei", 4)
generals.ofl__huanjie:addSkills { "gongmou", "ofl_shi__zhengshuo" }
generals.ofl__huanjie.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__huanjie"] = "势桓阶",
  ["#ofl__huanjie"] = "才周托命",
  ["illustrator:ofl__huanjie"] = "特特肉",

  ["~ofl__huanjie"] = "陛下厚遇，臣唯结草相报。",
}

generals.ofl__caozhen = General:new(extension, "ofl__caozhen", "wei", 4)
generals.ofl__caozhen:addSkills { "ofl__sifeng" }
generals.ofl__caozhen.headnote = "E8005畅玩兵势篇"
Fk:loadTranslationTable {
  ["ofl__caozhen"] = "势曹真",
  ["#ofl__caozhen"] = "荷国天督",
  ["illustrator:ofl__caozhen"] = "特特肉",

  ["~ofl__caozhen"] = "西蜀未平，急病先至……",
}

generals.hanxin = General:new(extension, "hanxin", "qun", 4)
generals.hanxin:addSkills { "ofl__baijiang", "bingxian" }
generals.hanxin.headnote = "E0067典藏大合集补充包"
Fk:loadTranslationTable {
  ["hanxin"] = "韩信",
  ["#hanxin"] = "汉初三杰",
  ["illustrator:hanxin"] = "凝聚永恒",
}

generals.ofl2__godjiangwei = General:new(extension, "ofl2__godjiangwei", "god", 4)
generals.ofl2__godjiangwei:addSkills { "ofl__guxuan", "ofl__juejin", "ofl__huitian", "ofl__xingzhen" }
generals.ofl2__godjiangwei.headnote = "G1001藏锋限定（移动版）"
Fk:loadTranslationTable {
  ["ofl2__godjiangwei"] = "神姜维",
  ["#ofl2__godjiangwei"] = "万民承霖",
  ["illustrator:ofl2__godjiangwei"] = "第七个桔子",

  ["!ofl2__godjiangwei"] = "封神祚曜星炎汉，敕天光逐影宸明！",
  ["~ofl2__godjiangwei"] = "永安星落，陇上风歇，今独维终此穷途……",
}

generals.ofl__huangfusong = General:new(extension, "ofl__huangfusong", "qun", 1, 4)
generals.ofl__huangfusong:addSkills { "ofl__chaozhen", "ofl__lianjie", "ofl__jiangxian" }
generals.ofl__huangfusong.headnote = "G1002藏锋限定（一将成名版）"
Fk:loadTranslationTable {
  ["ofl__huangfusong"] = "武皇甫嵩",
  ["#ofl__huangfusong"] = "襄武翼汉",
  ["illustrator:ofl__huangfusong"] = "鬼画府",

  ["~ofl__huangfusong"] = "此心向汉，罪复何言！",
}

generals.ofl6__guanyu = General:new(extension, "ofl6__guanyu", "shu", 4)
generals.ofl6__guanyu:addSkills { "ofl__guanwu", "weishi", "juao" }
generals.ofl6__guanyu.headnote = "G1002藏锋限定（一将成名版）"
Fk:loadTranslationTable{
  ["ofl6__guanyu"] = "谋关羽",
  ["#ofl6__guanyu"] = "单刀赴会",
  --["illustrator:ofl6__guanyu"] = "",

  ["$ex__wusheng_ofl6__guanyu1"] = "曹公你且上前来，一试我青龙偃月。",
  ["$ex__wusheng_ofl6__guanyu2"] = "看那边旌旗招展，三两步狭路相逢。",
  ["$weishi_ofl6__guanyu1"] = "一腔赤胆昭日月，义存千古映青天！",
  ["$weishi_ofl6__guanyu2"] = "秉忠义伐魏拒吴，显威灵荡寇伏魔！",
  ["$juao_ofl6__guanyu1"] = "何以定国安邦，且试我掌中青龙。",
  ["$juao_ofl6__guanyu2"] = "大江涌尽英雄血，此去当留吾名！",
  ["~ofl6__guanyu"] = "唉，罢了。就说是你关二爷释放奸曹。",
}

generals.ofl2__miheng = General:new(extension, "ofl2__miheng", "qun", 3)
generals.ofl2__miheng:addSkills { "kuangjuan", "ofl2__feibian" }
generals.ofl2__miheng.headnote = "G1003藏锋限定（OL版）"
Fk:loadTranslationTable{
  ["ofl2__miheng"] = "祢衡",
  ["#ofl2__miheng"] = "狂才傲世",
  --["illustrator:ofl2__miheng"] = "",

  ["$kuangjuan_ofl2__miheng1"] = "吃我一槌，震尔面皮如震鼓！",
  ["$kuangjuan_ofl2__miheng2"] = "我有狂病，可医诸君恶疾！",
  ["~ofl2__miheng"] = "若要我头，除非阎王亲唤，神鬼来勾！",
}

generals.yuefei = General:new(extension, "yuefei", "qun", 4)
generals.yuefei:addSkills { "banzhao", "kefu", "guqingy" }
generals.yuefei.headnote = "E0064羊年典藏礼盒"
Fk:loadTranslationTable {
  ["yuefei"] = "岳飞",
  ["#yuefei"] = "精忠报国",
  ["illustrator:yuefei"] = "君桓文化",
}

return extension
