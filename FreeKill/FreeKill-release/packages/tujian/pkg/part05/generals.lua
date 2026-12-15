-- generals of part05 (generated from the worklist; skills live in ./skills)
return function(extension)
  local g
  g = General:new(extension, "tj057__zhaoyan", "wei", 4, 4)
  g:addSkills{ "tj057__funing", "tj057__bingji" }
  g = General:new(extension, "tj079__mouhuangquan", "wei", 4, 4)
  g:addSkills{ "tj079__qiaodui", "tj079__tuicheng" }
  g = General:new(extension, "tj114__ganfuren", "shu", 3, 3, General.Female)
  g:addSkills{ "tj114__shushen", "tj114__huangsi" }
  g = General:new(extension, "tj045__liuye", "wei", 4, 4)
  g:addSkills{ "tj045__poyuan", "tj045__huace" }
  g = General:new(extension, "tj177__panghong", "shu", 3, 3)
  g:addSkills{ "tj177__pingzhi", "tj177__gangjian" }
  g = General:new(extension, "tj260__zhupeilan", "wu", 3, 3, General.Female)
  g:addSkills{ "tj260__cilv", "tj260__tongdao" }
  g = General:new(extension, "tj147__moumizhu", "shu", 3, 3)
  g:addSkills{ "tj147__ziyuan", "tj147__jugu" }
  g = General:new(extension, "tj110__moujiangwei", "shu", 3, 4)
  g:addSkills{ "tj110__juemou", "tj110__fuzhan" }
  g = General:new(extension, "tj182__lizhaoyi", "shu", 3, 3, General.Female)
  g:addSkills{ "tj182__mingjie", "tj182__xianfu" }
  g = General:new(extension, "tj306__fuwan", "qun", 4, 4)
  g:addSkills{ "tj306__moukui", "tj306__yizhao" }
  g = General:new(extension, "tj334__fanyufeng", "qun", 4, 4, General.Female)
  g:addSkills{ "tj334__bazhan", "tj334__jiaoying" }
  g = General:new(extension, "tj359__wufu", "qun", 4, 4)
  g:addSkills{ "tj359__zhonge", "tj359__juekai" }
  g = General:new(extension, "tj046__moumajun", "wei", 4, 4)
  g:addSkills{ "tj046__gongqiao", "tj046__jingyi" }
  g = General:new(extension, "tj190__mouhuanggai", "wu", 4, 4)
  g:addSkills{ "tj190__lieji", "tj190__quzhou" }
  g = General:new(extension, "tj041__mouwangji", "wei", 3, 3)
  g:addSkills{ "tj041__qizhi", "tj041__jinqu", "tj041__qiaozhan" }
  g = General:new(extension, "tj115__mouxushu", "shu", 4, 4)
  g:addSkills{ "tj115__zhuhai", "tj115__qianxin" }
  g:addRelatedSkills{ "tj115__jianyan" }
  g = General:new(extension, "tj191__mouzhouyu", "wu", 4, 4)
  g:addSkills{ "tj191__ronghuo", "tj191__yingmou" }
  g = General:new(extension, "tj153__moupuyuan", "shu", 4, 4)
  g:addSkills{ "tj153__tianjiang", "tj153__zhuren" }
  g = General:new(extension, "tj207__moudingfeng", "wu", 4, 4)
  g:addSkills{ "tj207__duanbing", "tj207__fenxun" }
  g = General:new(extension, "tj030__guohuai", "wei", 4, 4)
  g:addSkills{ "tj030__jingce", "tj030__yuanlve" }
  g = General:new(extension, "tj186__mozhouyu", "wu", 4, 4)
  g:addSkills{ "tj186__jiehuo", "tj186__xianger", "tj186__mieguo" }
  g = General:new(extension, "tj065__caojinyu", "wei", 4, 4, General.Female)
  g:addSkills{ "tj065__yuqi", "tj065__shanshen", "tj065__xianjing" }
  g = General:new(extension, "tj357__shia", "qun", 5, 5)
  g:addSkills{ "tj357__liren", "tj357__jianchu" }
  g:addRelatedSkills{ "tj357__jige" }
  g = General:new(extension, "tj130__liufeng", "shu", 4, 4)
  g:addSkills{ "tj130__xiansi", "tj130__duojun" }
  g = General:new(extension, "tj313__zuwangyun", "qun", 4, 4)
  g:addSkills{ "tj313__lianji", "tj313__jingong", "tj313__zhongliu" }
  g = General:new(extension, "tj227__cenhun", "wu", 4, 4)
  g:addSkills{ "tj227__baoshi", "tj227__xinggong", "tj227__lianhuo" }
  g = General:new(extension, "tj007__mouguojia", "wei", 3, 3)
  g:addSkills{ "tj007__xianmou", "tj007__lunshi" }
  g:addRelatedSkills{ "tj007__yiji" }

  Fk:loadTranslationTable{
    ["tj057__zhaoyan"] = "赵俨",
    ["#tj057__zhaoyan"] = "扬历干功",
    ["designer:tj057__zhaoyan"] = "图鉴",
    ["tj079__mouhuangquan"] = "谋黄权",
    ["#tj079__mouhuangquan"] = "智答魏诏",
    ["designer:tj079__mouhuangquan"] = "图鉴",
    ["tj114__ganfuren"] = "甘夫人",
    ["#tj114__ganfuren"] = "缝思盼子",
    ["designer:tj114__ganfuren"] = "图鉴",
    ["tj045__liuye"] = "刘晔",
    ["#tj045__liuye"] = "石破天惊",
    ["designer:tj045__liuye"] = "图鉴",
    ["tj177__panghong"] = "庞宏",
    ["#tj177__panghong"] = "针砭时弊",
    ["designer:tj177__panghong"] = "图鉴",
    ["tj260__zhupeilan"] = "朱佩兰",
    ["#tj260__zhupeilan"] = "兰亭暮雨",
    ["designer:tj260__zhupeilan"] = "图鉴",
    ["tj147__moumizhu"] = "谋糜竺",
    ["#tj147__moumizhu"] = "喜挽金财",
    ["designer:tj147__moumizhu"] = "图鉴",
    ["tj110__moujiangwei"] = "谋姜维",
    ["#tj110__moujiangwei"] = "锲谋昭汉",
    ["designer:tj110__moujiangwei"] = "图鉴",
    ["tj182__lizhaoyi"] = "李昭仪",
    ["#tj182__lizhaoyi"] = "贞骨陨玉",
    ["designer:tj182__lizhaoyi"] = "图鉴",
    ["tj306__fuwan"] = "伏完",
    ["#tj306__fuwan"] = "诏毁汉危",
    ["designer:tj306__fuwan"] = "图鉴",
    ["tj334__fanyufeng"] = "樊玉凤",
    ["#tj334__fanyufeng"] = "春晓芳菲",
    ["designer:tj334__fanyufeng"] = "图鉴",
    ["tj359__wufu"] = "伍孚",
    ["#tj359__wufu"] = "忠虹贯日",
    ["designer:tj359__wufu"] = "图鉴",
    ["tj046__moumajun"] = "谋马钧",
    ["#tj046__moumajun"] = "重器神工",
    ["designer:tj046__moumajun"] = "图鉴",
    ["tj190__mouhuanggai"] = "谋黄盖",
    ["#tj190__mouhuanggai"] = "计定功成",
    ["designer:tj190__mouhuanggai"] = "图鉴",
    ["tj041__mouwangji"] = "谋王基",
    ["#tj041__mouwangji"] = "清奢明水",
    ["designer:tj041__mouwangji"] = "图鉴",
    ["tj115__mouxushu"] = "谋徐庶",
    ["#tj115__mouxushu"] = "义胆侠心",
    ["designer:tj115__mouxushu"] = "图鉴",
    ["tj191__mouzhouyu"] = "谋周瑜",
    ["#tj191__mouzhouyu"] = "江山如画",
    ["designer:tj191__mouzhouyu"] = "图鉴",
    ["tj153__moupuyuan"] = "谋蒲元",
    ["#tj153__moupuyuan"] = "战场绝版",
    ["designer:tj153__moupuyuan"] = "图鉴",
    ["tj207__moudingfeng"] = "谋丁奉",
    ["#tj207__moudingfeng"] = "夺锦争喧",
    ["designer:tj207__moudingfeng"] = "图鉴",
    ["tj030__guohuai"] = "郭淮",
    ["#tj030__guohuai"] = "紫电霆击",
    ["designer:tj030__guohuai"] = "图鉴",
    ["tj186__mozhouyu"] = "魔周瑜",
    ["#tj186__mozhouyu"] = "哀弦万耳惊",
    ["designer:tj186__mozhouyu"] = "图鉴",
    ["tj065__caojinyu"] = "曹金玉",
    ["#tj065__caojinyu"] = "瓷语青花",
    ["designer:tj065__caojinyu"] = "图鉴",
    ["tj357__shia"] = "史阿",
    ["#tj357__shia"] = "传锋承刃",
    ["designer:tj357__shia"] = "图鉴",
    ["tj130__liufeng"] = "刘封",
    ["#tj130__liufeng"] = "立嗣陷危",
    ["designer:tj130__liufeng"] = "图鉴",
    ["tj313__zuwangyun"] = "族王允",
    ["#tj313__zuwangyun"] = "文和乱武",
    ["designer:tj313__zuwangyun"] = "图鉴",
    ["tj227__cenhun"] = "岑昏",
    ["#tj227__cenhun"] = "铁索封江",
    ["designer:tj227__cenhun"] = "图鉴",
    ["tj007__mouguojia"] = "谋郭嘉",
    ["#tj007__mouguojia"] = "陌雪初晴",
    ["designer:tj007__mouguojia"] = "图鉴",
  }
  do
    local g = General:new(extension, "tj244__mouluji", "wu", 3, 3)
    g:addSkills { "tj244__huaiju", "tj244__yili", "tj244__huibian" }
    Fk:loadTranslationTable{
      ["tj244__mouluji"] = "谋陆绩",
      ["#tj244__mouluji"] = "玉桂月满",
      ["designer:tj244__mouluji"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj113__mouzhurong", "shu", 4, 4, General.Female)
    g:addSkills { "tj113__manhou", "tj113__xiangzhen" }
    Fk:loadTranslationTable{
      ["tj113__mouzhurong"] = "谋祝融",
      ["#tj113__mouzhurong"] = "巾帼花武",
      ["designer:tj113__mouzhurong"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj185__jieganning", "wu", 4, 7)
    g:addSkills { "tj185__poxi", "tj185__jieying" }
    Fk:loadTranslationTable{
      ["tj185__jieganning"] = "界甘宁",
      ["#tj185__jieganning"] = "神威如芒",
      ["designer:tj185__jieganning"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj124__jiefazheng", "shu", 3, 3)
    g:addSkills { "tj124__enyuan", "tj124__xuanhuo", "tj124__youbing" }
    Fk:loadTranslationTable{
      ["tj124__jiefazheng"] = "界法正",
      ["#tj124__jiefazheng"] = "恩怨如火",
      ["designer:tj124__jiefazheng"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj023__mouxunyou", "wei", 3, 3)
    g:addSkills { "tj023__xishi", "tj023__weimo", "tj023__qice" }
    Fk:loadTranslationTable{
      ["tj023__mouxunyou"] = "谋荀攸",
      ["#tj023__mouxunyou"] = "扭转乾坤",
      ["designer:tj023__mouxunyou"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj048__moujikang", "wei", 3, 3)
    g:addSkills { "tj048__hexian", "tj048__juexiang" }
    Fk:loadTranslationTable{
      ["tj048__moujikang"] = "谋嵇康",
      ["#tj048__moujikang"] = "龙生九子",
      ["designer:tj048__moujikang"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj274__jieyuanshao", "qun", 4, 4)
    g:addSkills { "tj274__mengshou", "tj274__hetao", "tj274__yufeng", "tj274__mingmen" }
    Fk:loadTranslationTable{
      ["tj274__jieyuanshao"] = "界袁绍",
      ["#tj274__jieyuanshao"] = "率盟伐董",
      ["designer:tj274__jieyuanshao"] = "图鉴",
    }
  end
end
