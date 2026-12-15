-- generals of part03 (generated from the worklist; skills live in ./skills)
return function(extension)
  local g
  g = General:new(extension, "tj261__sunlingluan", "wu", 4, 4, General.Female)
  g:addSkills{ "tj261__lingle", "tj261__xidi" }
  g = General:new(extension, "tj348__zhanghuan", "qun", 4, 4)
  g:addSkills{ "tj348__yiju", "tj348__shuguo" }
  g = General:new(extension, "tj220__mouzhuran", "wu", 5, 5)
  g:addSkills{ "tj220__zhenyu", "tj220__jielu" }
  g = General:new(extension, "tj074__zhoubuyi", "wei", 3, 3)
  g:addSkills{ "tj074__shiji", "tj074__silun" }
  g = General:new(extension, "tj211__jiexusheng", "wu", 4, 4)
  g:addSkills{ "tj211__pojun", "tj211__tiebi" }
  g = General:new(extension, "tj040__moucaoang", "wei", 4, 4)
  g:addSkills{ "tj040__fengmin", "tj040__kangkai" }
  g = General:new(extension, "tj136__mouxiahoushi", "shu", 3, 3, General.Female)
  g:addSkills{ "tj136__yanyu", "tj136__qiaoshi" }
  g = General:new(extension, "tj350__zhangmancheng", "qun", 4, 4)
  g:addSkills{ "tj350__lvecheng", "tj350__zhongji" }
  g = General:new(extension, "tj347__matie", "qun", 5, 5)
  g:addSkills{ "tj347__zhuiji", "tj347__quxian" }
  g = General:new(extension, "tj254__zhouyi", "wu", 4, 4, General.Female)
  g:addSkills{ "tj254__zhukou", "tj254__mangqing" }
  g = General:new(extension, "tj060__qinghegongzhu", "wei", 3, 3, General.Female)
  g.shield = 1
  g:addSkills{ "tj060__zhangji", "tj060__zengou" }
  g = General:new(extension, "tj355__yanghong", "qun", 4, 4)
  g:addSkills{ "tj355__jianji", "tj355__yuanmo" }
  g = General:new(extension, "tj063__heguozhao", "wei", 3, 3, General.Female)
  g:addSkills{ "tj063__pianchong", "tj063__zunwei" }
  g = General:new(extension, "tj263__sunba", "wu", 4, 4)
  g:addSkills{ "tj263__jiedang", "tj263__jidi" }
  g = General:new(extension, "tj142__zhangxingcai", "shu", 3, 3, General.Female)
  g:addSkills{ "tj142__shenxian", "tj142__qiangwu", "tj142__huawu" }
  g = General:new(extension, "tj243__mouxuezong", "wu", 4, 4)
  g:addSkills{ "tj243__funan", "tj243__jiexun" }
  g = General:new(extension, "tj138__weiguanyinping", "shu", 4, 4, General.Female)
  g:addSkills{ "tj138__shaowei", "tj138__dichou" }
  g = General:new(extension, "tj208__mouzhugejin", "wu", 3, 3)
  g:addSkills{ "tj208__huanshi", "tj208__hongyuan", "tj208__mingzhe" }
  g = General:new(extension, "tj180__zhugejun", "shu", 4, 4)
  g:addSkills{ "tj180__gengdu", "tj180__gumai" }
  g = General:new(extension, "tj002__weicaocao", "wei", 4, 4)
  g:addSkills{ "tj002__duoyue", "tj002__junhe", "tj002__xiongwei" }
  g = General:new(extension, "tj022__mouwenpin", "wei", 5, 5)
  g:addSkills{ "tj022__zhenwei", "tj022__zhujiang" }
  g = General:new(extension, "tj175__huangwudie", "shu", 4, 4, General.Female)
  g:addSkills{ "tj175__shuangrui", "tj175__fuxie" }
  g:addRelatedSkills{ "tj175__shouxing", "tj175__shaxue" }
  g = General:new(extension, "tj299__mouliubiao", "qun", 3, 3)
  g:addSkills{ "tj299__zishou", "tj299__zongshi", "tj299__jujing" }
  g = General:new(extension, "tj033__jiecaorui", "wei", 3, 3)
  g:addSkills{ "tj033__huituo", "tj033__mingjian", "tj033__xingshuai" }
  g = General:new(extension, "tj278__weidongzhuo", "qun", 5, 5)
  g:addSkills{ "tj278__haoshou", "tj278__juchui", "tj278__guangyong", "tj278__baowei" }
  g = General:new(extension, "tj196__luxun", "wu", 3, 3)
  g:addSkills{ "tj196__qianshou", "tj196__tanlong", "tj196__xibei" }
  g = General:new(extension, "tj141__xingxiahouba", "shu", 5, 5)
  g:addSkills{ "tj141__weigu", "tj141__juefa" }
  g = General:new(extension, "tj361__jiejiping", "qun", 3, 3)
  g:addSkills{ "tj361__xunli", "tj361__zhishi", "tj361__lieyi" }
  g = General:new(extension, "tj262__panshu", "wu", 3, 3, General.Female)
  g:addSkills{ "tj262__zhiren", "tj262__yaner", "tj262__weiyi" }
  g = General:new(extension, "tj328__nanhualaoxian", "qun", 4, 4)
  g:addSkills{ "tj328__jinghe", "tj328__xuanhua", "tj328__zundao" }
  g = General:new(extension, "tj101__mouzhugeliang", "shu", 4, 4)
  g:addSkills{ "tj101__jingmou", "tj101__guyi" }
  g:addRelatedSkills{ "tj101__dingnan" }
  g = General:new(extension, "tj315__simahui", "qun", 3, 3)
  g:addSkills{ "tj315__jianjie", "tj315__chenghao", "tj315__yinshi" }
  g:addRelatedSkills{ "tj315__huoji", "tj315__lianhuan", "tj315__yeyan" }

  Fk:loadTranslationTable{
    ["tj261__sunlingluan"] = "孙翎鸾",
    ["#tj261__sunlingluan"] = "弦凤栖梧",
    ["designer:tj261__sunlingluan"] = "图鉴",
    ["tj348__zhanghuan"] = "张奂",
    ["#tj348__zhanghuan"] = "正身洁己",
    ["designer:tj348__zhanghuan"] = "图鉴",
    ["tj220__mouzhuran"] = "谋朱然",
    ["#tj220__mouzhuran"] = "孤城镇岳",
    ["designer:tj220__mouzhuran"] = "图鉴",
    ["tj074__zhoubuyi"] = "周不疑",
    ["#tj074__zhoubuyi"] = "云上拾逸",
    ["designer:tj074__zhoubuyi"] = "图鉴",
    ["tj211__jiexusheng"] = "界徐盛",
    ["#tj211__jiexusheng"] = "破军杀将",
    ["designer:tj211__jiexusheng"] = "图鉴",
    ["tj040__moucaoang"] = "谋曹昂",
    ["#tj040__moucaoang"] = "两全忠孝",
    ["designer:tj040__moucaoang"] = "图鉴",
    ["tj136__mouxiahoushi"] = "谋夏侯氏",
    ["#tj136__mouxiahoushi"] = "战场绝版",
    ["designer:tj136__mouxiahoushi"] = "图鉴",
    ["tj350__zhangmancheng"] = "张曼成",
    ["#tj350__zhangmancheng"] = "蚁萃宛洛",
    ["designer:tj350__zhangmancheng"] = "图鉴",
    ["tj347__matie"] = "马铁",
    ["#tj347__matie"] = "继志伏波",
    ["designer:tj347__matie"] = "图鉴",
    ["tj254__zhouyi"] = "周夷",
    ["#tj254__zhouyi"] = "靛情雨黛",
    ["designer:tj254__zhouyi"] = "图鉴",
    ["tj060__qinghegongzhu"] = "清河公主",
    ["#tj060__qinghegongzhu"] = "清雅趣逗",
    ["designer:tj060__qinghegongzhu"] = "图鉴",
    ["tj355__yanghong"] = "杨弘",
    ["#tj355__yanghong"] = "柔迩驭远",
    ["designer:tj355__yanghong"] = "图鉴",
    ["tj063__heguozhao"] = "合郭照",
    ["#tj063__heguozhao"] = "碧海青天",
    ["designer:tj063__heguozhao"] = "图鉴",
    ["tj263__sunba"] = "孙霸",
    ["#tj263__sunba"] = "庶怨嫡位",
    ["designer:tj263__sunba"] = "图鉴",
    ["tj142__zhangxingcai"] = "张星彩",
    ["#tj142__zhangxingcai"] = "临军对阵",
    ["designer:tj142__zhangxingcai"] = "图鉴",
    ["tj243__mouxuezong"] = "谋薛综",
    ["#tj243__mouxuezong"] = "渡海南征",
    ["designer:tj243__mouxuezong"] = "图鉴",
    ["tj138__weiguanyinping"] = "威关银屏",
    ["#tj138__weiguanyinping"] = "凋棠醒春薄",
    ["designer:tj138__weiguanyinping"] = "图鉴",
    ["tj208__mouzhugejin"] = "谋诸葛瑾",
    ["#tj208__mouzhugejin"] = "才猷蕴借",
    ["designer:tj208__mouzhugejin"] = "图鉴",
    ["tj180__zhugejun"] = "诸葛均",
    ["#tj180__zhugejun"] = "三珠之隐根",
    ["designer:tj180__zhugejun"] = "图鉴",
    ["tj002__weicaocao"] = "威曹操",
    ["#tj002__weicaocao"] = "山海归心",
    ["designer:tj002__weicaocao"] = "图鉴",
    ["tj022__mouwenpin"] = "谋文聘",
    ["#tj022__mouwenpin"] = "坚城宿将",
    ["designer:tj022__mouwenpin"] = "图鉴",
    ["tj175__huangwudie"] = "黄舞蝶",
    ["#tj175__huangwudie"] = "月澜蝶影",
    ["designer:tj175__huangwudie"] = "图鉴",
    ["tj299__mouliubiao"] = "谋刘表",
    ["#tj299__mouliubiao"] = "柔情钰露",
    ["designer:tj299__mouliubiao"] = "图鉴",
    ["tj033__jiecaorui"] = "界曹叡",
    ["#tj033__jiecaorui"] = "玺握天下",
    ["designer:tj033__jiecaorui"] = "图鉴",
    ["tj278__weidongzhuo"] = "威董卓",
    ["#tj278__weidongzhuo"] = "天魔乱舞",
    ["designer:tj278__weidongzhuo"] = "图鉴",
    ["tj196__luxun"] = "陆逊",
    ["#tj196__luxun"] = "社稷心膂",
    ["designer:tj196__luxun"] = "图鉴",
    ["tj141__xingxiahouba"] = "星夏侯霸",
    ["#tj141__xingxiahouba"] = "箍围抗尽",
    ["designer:tj141__xingxiahouba"] = "图鉴",
    ["tj361__jiejiping"] = "界吉平",
    ["#tj361__jiejiping"] = "疴龙如鸩",
    ["designer:tj361__jiejiping"] = "图鉴",
    ["tj262__panshu"] = "潘淑",
    ["#tj262__panshu"] = "繁囿引芳",
    ["designer:tj262__panshu"] = "图鉴",
    ["tj328__nanhualaoxian"] = "南华老仙",
    ["#tj328__nanhualaoxian"] = "仙人指路",
    ["designer:tj328__nanhualaoxian"] = "图鉴",
    ["tj101__mouzhugeliang"] = "谋诸葛亮",
    ["#tj101__mouzhugeliang"] = "威谋定疆",
    ["designer:tj101__mouzhugeliang"] = "图鉴",
    ["tj315__simahui"] = "司马徽",
    ["#tj315__simahui"] = "山林隐士",
    ["designer:tj315__simahui"] = "图鉴",
  }
end
