-- tujian part00: generals. Returns a function(extension).
-- Skills granted by another skill (e.g. 铁骑 via 雄异) are not innate; they are linked through the
-- granting skill's `related_skills`, so they still show up on the general card.
return function(extension)
  do
    local general = General:new(extension, "tj166__guanning", "shu", 4, 4)
    general:addSkills { "tj166__xiuwen", "tj166__longsong" }
  end
  do
    local general = General:new(extension, "tj172__xizheng", "shu", 4, 4)
    general:addSkills { "tj172__danyi", "tj172__wencan" }
  end
  do
    local general = General:new(extension, "tj212__mouxusheng", "wu", 4, 4)
    general:addSkills { "tj212__qinqiang", "tj212__yizhen" }
  end
  do
    local general = General:new(extension, "tj183__weisunquan", "wu", 4, 4)
    general:addSkills { "tj183__woheng", "tj183__yuhui" }
  end
  do
    local general = General:new(extension, "tj012__xingcaoren", "wei", 5, 5)
    general:addSkills { "tj012__sujun", "tj012__lifeng", "tj012__yinfeng" }
  end
  do
    local general = General:new(extension, "tj167__zhangjinyun", "shu", 4, 4, General.Female)
    general:addSkills { "tj167__huizhi", "tj167__jijiao" }
  end
  do
    local general = General:new(extension, "tj082__moqiongshu", "wei", 4, 4, General.Female)
    general:addSkills { "tj082__wanchan", "tj082__jiangzhi" }
  end
  do
    local general = General:new(extension, "tj150__xujing", "shu", 3, 3)
    general:addSkills { "tj150__shangyu", "tj150__caixia" }
  end
  do
    local general = General:new(extension, "tj346__mengyou", "qun", 5, 5)
    general:addSkills { "tj346__manyi", "tj346__manzhi" }
  end
  do
    local general = General:new(extension, "tj068__zhaoang", "wei", 3, 4)
    general:addSkills { "tj068__zhongjie", "tj068__sushou" }
  end
  do
    local general = General:new(extension, "tj242__xushi", "wu", 3, 3, General.Female)
    general:addSkills { "tj242__wengua", "tj242__fuzhu" }
  end
  do
    local general = General:new(extension, "tj249__luyusheng", "wu", 4, 4, General.Female)
    general:addSkills { "tj249__zhente", "tj249__zhiwei" }
  end
  do
    local general = General:new(extension, "tj228__dengwantang", "wu", 4, 4, General.Female)
    general:addSkills { "tj228__daijia", "tj228__chengchong" }
  end
  do
    local general = General:new(extension, "tj125__pangtong", "shu", 1, 1)
    general:addSkills { "tj125__luansuo", "tj125__fengliao", "tj125__kunyu" }
  end
  do
    local general = General:new(extension, "tj210__lukang", "wu", 4, 4)
    general:addSkills { "tj210__qianjie", "tj210__jueyan", "tj210__huairou" }
  end
  -- tj311__zhanglu：旧牌面的版本已撤下（原在 fk-tujian/retired/，2026-12-14 归档到 sanguosha/_archive/fk-tujian/retired-part00/），现行版本在 part10
  do
    local general = General:new(extension, "tj271__weilvbu", "qun", 5, 5)
    general:addSkills { "tj271__xiaowu", "tj271__baguan" }
  end
  do
    local general = General:new(extension, "tj329__zhangdaoling", "qun", 4, 4)
    general:addSkills { "tj329__tianshi", "tj329__mizhuan", "tj329__shenhuo" }
  end
  do
    local general = General:new(extension, "tj287__mateng", "qun", 4, 4)
    general:addSkills { "tj287__yuma", "tj287__xiongyi" }
  end
  do
    local general = General:new(extension, "tj283__jiezhangjiao", "qun", 3, 3)
    general:addSkills { "tj283__leibao", "tj283__guidao", "tj283__huangtian" }
  end
  do
    local general = General:new(extension, "tj230__mousunluyu", "wu", 3, 3, General.Female)
    general:addSkills { "tj230__meibu", "tj230__mumu" }
  end
  do
    local general = General:new(extension, "tj051__caoying", "wei", 4, 4, General.Female)
    general:addSkills { "tj051__lingren", "tj051__fujian" }
  end
  do
    local general = General:new(extension, "tj343__zerong", "qun", 4, 4)
    general:addSkills { "tj343__cansi", "tj343__fuzong" }
  end
  do
    local general = General:new(extension, "tj059__xiahouxuan", "wei", 4, 4)
    general:addSkills { "tj059__boxuan", "tj059__yizheng", "tj059__guilin" }
  end
  do
    local general = General:new(extension, "tj039__weicaiwenji", "wei", 3, 3, General.Female)
    general:addSkills { "tj039__moshi", "tj039__chenqing", "tj039__caiyun" }
  end
  do
    local general = General:new(extension, "tj289__mohuaxiong", "qun", 6, 6)
    general:addSkills { "tj289__yaowu", "tj289__shizhan", "tj289__moqu" }
  end
  do
    local general = General:new(extension, "tj290__hetaihou", "qun", 3, 3, General.Female)
    general:addSkills { "tj290__shexie", "tj290__chuhuan", "tj290__nongquan" }
  end
  do
    local general = General:new(extension, "tj194__moudaqiao", "wu", 3, 3, General.Female)
    general:addSkills { "tj194__guose", "tj194__liuli" }
  end
  do
    local general = General:new(extension, "tj215__jiebulianshi", "wu", 3, 3, General.Female)
    general:addSkills { "tj215__anxu", "tj215__shuyi", "tj215__zhuiyi" }
  end
  do
    local general = General:new(extension, "tj109__jiejiangwei", "shu", 4, 4)
    general:addSkills { "tj109__jiaozhen", "tj109__qilin", "tj109__jiufa" }
  end
  do
    local general = General:new(extension, "tj368__shensunce", "god", 1, 6)
    general:addSkills { "tj368__yingba", "tj368__fuhai", "tj368__pinghe" }
  end
  do
    local general = General:new(extension, "tj279__jiejiaxu", "qun", 3, 3)
    general:addSkills { "tj279__youren", "tj279__luanwu", "tj279__weimu" }
  end
  do
    local general = General:new(extension, "tj016__weicaopi", "wei", 4, 4)
    general:addSkills { "tj016__sugang", "tj016__dianlun", "tj016__songwei" }
  end
  do
    local general = General:new(extension, "tj096__wuguanyu", "shu", 5, 5)
    general:addSkills { "tj096__juewu", "tj096__wuyou", "tj096__yixian" }
  end
  do
    local general = General:new(extension, "tj111__mouliuchan", "shu", 3, 3)
    general:addSkills { "tj111__guihan", "tj111__renxian", "tj111__yanzuo" }
  end
  do
    local general = General:new(extension, "tj062__caomao", "wei", 4, 4)
    general:addSkills { "tj062__qianlong", "tj062__weitong" }
  end

  Fk:loadTranslationTable{
    ["tj166__guanning"] = "关宁",
    ["#tj166__guanning"] = "承义秉文",
    ["designer:tj166__guanning"] = "图鉴",
    ["tj172__xizheng"] = "郤正",
    ["#tj172__xizheng"] = "君子有取",
    ["designer:tj172__xizheng"] = "图鉴",
    ["tj212__mouxusheng"] = "谋徐盛",
    ["#tj212__mouxusheng"] = "穰苴之风",
    ["designer:tj212__mouxusheng"] = "图鉴",
    ["tj183__weisunquan"] = "威孙权",
    ["#tj183__weisunquan"] = "会凌绝顶",
    ["designer:tj183__weisunquan"] = "图鉴",
    ["tj012__xingcaoren"] = "星曹仁",
    ["#tj012__xingcaoren"] = "伏波四方",
    ["designer:tj012__xingcaoren"] = "图鉴",
    ["tj167__zhangjinyun"] = "张瑾云",
    ["#tj167__zhangjinyun"] = "暖枫袅袅",
    ["designer:tj167__zhangjinyun"] = "图鉴",
    ["tj082__moqiongshu"] = "莫琼树",
    ["#tj082__moqiongshu"] = "姝丽风华",
    ["designer:tj082__moqiongshu"] = "图鉴",
    ["tj150__xujing"] = "许靖",
    ["#tj150__xujing"] = "璞玉有瑕",
    ["designer:tj150__xujing"] = "图鉴",
    ["tj346__mengyou"] = "孟优",
    ["#tj346__mengyou"] = "蛮鹜象袭",
    ["designer:tj346__mengyou"] = "图鉴",
    ["tj068__zhaoang"] = "赵昂",
    ["#tj068__zhaoang"] = "剜心筑城",
    ["designer:tj068__zhaoang"] = "图鉴",
    ["tj242__xushi"] = "徐氏",
    ["#tj242__xushi"] = "节义双全",
    ["designer:tj242__xushi"] = "图鉴",
    ["tj249__luyusheng"] = "陆郁生",
    ["#tj249__luyusheng"] = "楚楚菁华",
    ["designer:tj249__luyusheng"] = "图鉴",
    ["tj228__dengwantang"] = "邓晚棠",
    ["#tj228__dengwantang"] = "棠花倚梦",
    ["designer:tj228__dengwantang"] = "图鉴",
    ["tj125__pangtong"] = "庞统",
    ["#tj125__pangtong"] = "臻华福天",
    ["designer:tj125__pangtong"] = "图鉴",
    ["tj210__lukang"] = "陆抗",
    ["#tj210__lukang"] = "受敌药医",
    ["designer:tj210__lukang"] = "图鉴",
    ["tj271__weilvbu"] = "威吕布",
    ["#tj271__weilvbu"] = "虓虎叱北地",
    ["designer:tj271__weilvbu"] = "图鉴",
    ["tj329__zhangdaoling"] = "张道陵",
    ["#tj329__zhangdaoling"] = "篆符敕星",
    ["designer:tj329__zhangdaoling"] = "图鉴",
    ["tj287__mateng"] = "马腾",
    ["#tj287__mateng"] = "横刀跃马",
    ["designer:tj287__mateng"] = "图鉴",
    ["tj283__jiezhangjiao"] = "界张角",
    ["#tj283__jiezhangjiao"] = "道赦寰宇",
    ["designer:tj283__jiezhangjiao"] = "图鉴",
    ["tj230__mousunluyu"] = "谋孙鲁育",
    ["#tj230__mousunluyu"] = "战场荣耀",
    ["designer:tj230__mousunluyu"] = "图鉴",
    ["tj051__caoying"] = "曹婴",
    ["#tj051__caoying"] = "长夜临曦",
    ["designer:tj051__caoying"] = "图鉴",
    ["tj343__zerong"] = "笮融",
    ["#tj343__zerong"] = "一念佛魔",
    ["designer:tj343__zerong"] = "图鉴",
    ["tj059__xiahouxuan"] = "夏侯玄",
    ["#tj059__xiahouxuan"] = "玄隐山林",
    ["designer:tj059__xiahouxuan"] = "图鉴",
    ["tj039__weicaiwenji"] = "魏蔡文姬",
    ["#tj039__weicaiwenji"] = "姝丽风华",
    ["designer:tj039__weicaiwenji"] = "图鉴",
    ["tj289__mohuaxiong"] = "魔华雄",
    ["#tj289__mohuaxiong"] = "斩将攫石",
    ["designer:tj289__mohuaxiong"] = "图鉴",
    ["tj290__hetaihou"] = "何太后",
    ["#tj290__hetaihou"] = "耀紫迷幻",
    ["designer:tj290__hetaihou"] = "图鉴",
    ["tj194__moudaqiao"] = "谋大乔",
    ["#tj194__moudaqiao"] = "珠玉琳琅",
    ["designer:tj194__moudaqiao"] = "图鉴",
    ["tj215__jiebulianshi"] = "界步练师",
    ["#tj215__jiebulianshi"] = "无冕之后",
    ["designer:tj215__jiebulianshi"] = "图鉴",
    ["tj109__jiejiangwei"] = "界姜维",
    ["#tj109__jiejiangwei"] = "星河麒麟",
    ["designer:tj109__jiejiangwei"] = "图鉴",
    ["tj368__shensunce"] = "神孙策",
    ["#tj368__shensunce"] = "搏浪涉江",
    ["designer:tj368__shensunce"] = "图鉴",
    ["tj279__jiejiaxu"] = "界贾诩",
    ["#tj279__jiejiaxu"] = "文和乱武",
    ["designer:tj279__jiejiaxu"] = "图鉴",
    ["tj016__weicaopi"] = "威曹丕",
    ["#tj016__weicaopi"] = "威泽四海都",
    ["designer:tj016__weicaopi"] = "图鉴",
    ["tj096__wuguanyu"] = "武关羽",
    ["#tj096__wuguanyu"] = "义武千秋",
    ["designer:tj096__wuguanyu"] = "图鉴",
    ["tj111__mouliuchan"] = "谋刘禅",
    ["#tj111__mouliuchan"] = "汉祚永延",
    ["designer:tj111__mouliuchan"] = "图鉴",
    ["tj062__caomao"] = "曹髦",
    ["#tj062__caomao"] = "枭龙破渊",
    ["designer:tj062__caomao"] = "图鉴",
  }
end
