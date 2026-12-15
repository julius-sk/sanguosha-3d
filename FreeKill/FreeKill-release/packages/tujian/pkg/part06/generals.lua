-- generals of part06 (auto-assembled list; skills live in ./skills)
return function(extension)
  local g
  g = General:new(extension, "tj338__weizhangliao", "qun", 4, 4)
  g:addSkills{ "tj338__yuxi", "tj338__porong" }
  g = General:new(extension, "tj084__liujinliupei", "wei", 3, 3, General.Female)
  g:addSkills{ "tj084__qixin", "tj084__jiusi" }
  g = General:new(extension, "tj237__zhangxuan", "wu", 4, 4, General.Female)
  g:addSkills{ "tj237__tongli", "tj237__shezang" }
  g = General:new(extension, "tj025__zhangchunhua", "wei", 3, 3, General.Female)
  g:addSkills{ "tj025__jueqing", "tj025__shangshi" }
  g = General:new(extension, "tj277__yanliang", "qun", 4, 4)
  g:addSkills{ "tj277__jizhan", "tj277__cuxia" }
  g = General:new(extension, "tj255__tengfanglan", "wu", 3, 3, General.Female)
  g:addSkills{ "tj255__luochong", "tj255__aichen" }
  g = General:new(extension, "tj339__qiliubei", "qun", 4, 4)
  g:addSkills{ "tj339__jishan", "tj339__zhenqiao" }
  g = General:new(extension, "tj181__cuizhi", "shu", 4, 4, General.Female)
  g:addSkills{ "tj181__ranlv", "tj181__juexun" }
  g = General:new(extension, "tj269__taohuang", "wu", 4, 4)
  g:addSkills{ "tj269__zhijue", "tj269__weiwei" }
  g = General:new(extension, "tj257__mouluotong", "wu", 3, 3)
  g:addSkills{ "tj257__juce", "tj257__kangming" }
  g = General:new(extension, "tj362__houzhaoning", "qun", 3, 3, General.Female)
  g:addSkills{ "tj362__wangzi", "tj362__herong" }
  g = General:new(extension, "tj004__mouxiahoudun", "wei", 4, 5)
  g.shield = 1
  g:addSkills{ "tj004__ganglie", "tj004__qingjian" }
  g = General:new(extension, "tj162__pengyang", "shu", 4, 4)
  g:addSkills{ "tj162__xiaofan", "tj162__tuishi", "tj162__cunmu" }
  g = General:new(extension, "tj098__moguanyu", "shu", 5, 5)
  g:addSkills{ "tj098__hanguo", "tj098__weiwo" }
  g:addRelatedSkills{ "tj098__wushen", "tj098__rende", "tj098__qingnang", "tj098__longyin" }
  g = General:new(extension, "tj200__weisunce", "wu", 5, 5)
  g:addSkills{ "tj200__zhifeng", "tj200__weijing" }
  g = General:new(extension, "tj148__zhaoxiang", "shu", 5, 5, General.Female)
  g:addSkills{ "tj148__fanghun", "tj148__fuhan" }
  g = General:new(extension, "tj132__zuwuyi", "shu", 4, 4)
  g:addSkills{ "tj132__benxi", "tj132__muyin" }
  g = General:new(extension, "tj344__yanxiang", "qun", 4, 4)
  g:addSkills{ "tj344__yuzheng", "tj344__suishi" }
  g = General:new(extension, "tj267__zhanghuai", "wu", 4, 4, General.Female)
  g:addSkills{ "tj267__laoyan", "tj267__jueyan" }
  g = General:new(extension, "tj275__weiyanliangwenchou", "qun", 5, 5)
  g:addSkills{ "tj275__juzhan", "tj275__tingzhu", "tj275__jietou" }
  g = General:new(extension, "tj256__ruiji", "wu", 4, 4, General.Female)
  g:addSkills{ "tj256__wangyuan", "tj256__liying", "tj256__lingyin" }
  g = General:new(extension, "tj209__xingzhugejin", "wu", 3, 3)
  g:addSkills{ "tj209__zunjian", "tj209__hongya" }
  g = General:new(extension, "tj128__guanping", "shu", 4, 4)
  g:addSkills{ "tj128__longyin", "tj128__jiezhong" }
  g = General:new(extension, "tj058__mouyanghu", "wei", 4, 4)
  g:addSkills{ "tj058__deshao", "tj058__mingfa" }
  g = General:new(extension, "tj330__tangji", "qun", 3, 3, General.Female)
  g:addSkills{ "tj330__kangge", "tj330__jielie" }
  g = General:new(extension, "tj168__zhaozhi", "shu", 4, 4)
  g:addSkills{ "tj168__tongguan", "tj168__mengjie" }
  g = General:new(extension, "tj018__moudengai", "wei", 4, 4)
  g:addSkills{ "tj018__zhouxi", "tj018__shijin" }

  Fk:loadTranslationTable{
    ["tj338__weizhangliao"] = "威张辽",
    ["#tj338__weizhangliao"] = "威锐镇西风",
    ["designer:tj338__weizhangliao"] = "图鉴",
    ["tj084__liujinliupei"] = "刘衿&刘佩",
    ["#tj084__liujinliupei"] = "千里婵娟",
    ["designer:tj084__liujinliupei"] = "图鉴",
    ["tj237__zhangxuan"] = "张嫙",
    ["#tj237__zhangxuan"] = "涟漪夏梦",
    ["designer:tj237__zhangxuan"] = "图鉴",
    ["tj025__zhangchunhua"] = "张春华",
    ["#tj025__zhangchunhua"] = "绰约多姿",
    ["designer:tj025__zhangchunhua"] = "图鉴",
    ["tj277__yanliang"] = "颜良",
    ["#tj277__yanliang"] = "猎颜四方",
    ["designer:tj277__yanliang"] = "图鉴",
    ["tj255__tengfanglan"] = "滕芳兰",
    ["#tj255__tengfanglan"] = "拈花靛情",
    ["designer:tj255__tengfanglan"] = "图鉴",
    ["tj339__qiliubei"] = "起刘备",
    ["#tj339__qiliubei"] = "负戎荷戈",
    ["designer:tj339__qiliubei"] = "图鉴",
    ["tj181__cuizhi"] = "崔芷",
    ["#tj181__cuizhi"] = "烈烛烬明",
    ["designer:tj181__cuizhi"] = "图鉴",
    ["tj269__taohuang"] = "陶璜",
    ["#tj269__taohuang"] = "威惠素著",
    ["designer:tj269__taohuang"] = "图鉴",
    ["tj257__mouluotong"] = "谋骆统",
    ["#tj257__mouluotong"] = "知寒始北",
    ["designer:tj257__mouluotong"] = "图鉴",
    ["tj362__houzhaoning"] = "侯昭宁",
    ["#tj362__houzhaoning"] = "贤助抚外",
    ["designer:tj362__houzhaoning"] = "图鉴",
    ["tj004__mouxiahoudun"] = "谋夏侯惇",
    ["#tj004__mouxiahoudun"] = "忠武烈火",
    ["designer:tj004__mouxiahoudun"] = "图鉴",
    ["tj162__pengyang"] = "彭羕",
    ["#tj162__pengyang"] = "瞋目屏鄙",
    ["designer:tj162__pengyang"] = "图鉴",
    ["tj098__moguanyu"] = "魔关羽",
    ["#tj098__moguanyu"] = "四海仰鼻息",
    ["designer:tj098__moguanyu"] = "图鉴",
    ["tj200__weisunce"] = "威孙策",
    ["#tj200__weisunce"] = "勇冠三江势",
    ["designer:tj200__weisunce"] = "图鉴",
    ["tj148__zhaoxiang"] = "赵襄",
    ["#tj148__zhaoxiang"] = "月痕芳影",
    ["designer:tj148__zhaoxiang"] = "图鉴",
    ["tj132__zuwuyi"] = "族吴懿",
    ["#tj132__zuwuyi"] = "燎原流火",
    ["designer:tj132__zuwuyi"] = "图鉴",
    ["tj344__yanxiang"] = "阎象",
    ["#tj344__yanxiang"] = "冢中鸣鸮",
    ["designer:tj344__yanxiang"] = "图鉴",
    ["tj267__zhanghuai"] = "张怀",
    ["#tj267__zhanghuai"] = "荷灯曳月",
    ["designer:tj267__zhanghuai"] = "图鉴",
    ["tj275__weiyanliangwenchou"] = "威颜良&文丑",
    ["#tj275__weiyanliangwenchou"] = "土鸡瓦犬",
    ["designer:tj275__weiyanliangwenchou"] = "图鉴",
    ["tj256__ruiji"] = "芮姬",
    ["#tj256__ruiji"] = "柔荑弄钺",
    ["designer:tj256__ruiji"] = "图鉴",
    ["tj209__xingzhugejin"] = "星诸葛瑾",
    ["#tj209__xingzhugejin"] = "释墨染卷",
    ["designer:tj209__xingzhugejin"] = "图鉴",
    ["tj128__guanping"] = "关平",
    ["#tj128__guanping"] = "贲勇直前",
    ["designer:tj128__guanping"] = "图鉴",
    ["tj058__mouyanghu"] = "谋羊祜",
    ["#tj058__mouyanghu"] = "剑影当锋",
    ["designer:tj058__mouyanghu"] = "图鉴",
    ["tj330__tangji"] = "唐姬",
    ["#tj330__tangji"] = "福泽金蕊",
    ["designer:tj330__tangji"] = "图鉴",
    ["tj168__zhaozhi"] = "赵直",
    ["#tj168__zhaozhi"] = "捕梦黄粱",
    ["designer:tj168__zhaozhi"] = "图鉴",
    ["tj018__moudengai"] = "谋邓艾",
    ["#tj018__moudengai"] = "引水熄炎",
    ["designer:tj018__moudengai"] = "图鉴",
  }
end
