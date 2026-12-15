-- tujian part01: generals. Returns a function(extension).
return function(extension)
  do
    local general = General:new(extension, "tj173__liutan", "shu", 4, 4, General.Female)
    general:addSkills { "tj173__jingyin", "tj173__chixing" }
  end
  do
    local general = General:new(extension, "tj252__lukai", "wu", 4, 4)
    general:addSkills { "tj252__bushi", "tj252__zhongzhuang" }
  end
  do
    local general = General:new(extension, "tj258__tenggongzhu", "wu", 4, 4, General.Female)
    general:addSkills { "tj258__xingchong", "tj258__liunian" }
  end
  do
    local general = General:new(extension, "tj093__weifeng", "wei", 3, 3)
    general:addSkills { "tj093__huozhong", "tj093__zhuguo" }
  end
  do
    local general = General:new(extension, "tj001__mocaocao", "wei", 3, 3)
    general:addSkills { "tj001__kuxin", "tj001__shigu" }
  end
  do
    local general = General:new(extension, "tj076__jiachong", "wei", 4, 4)
    general:addSkills { "tj076__beini", "tj076__shizong" }
  end
  do
    local general = General:new(extension, "tj072__caoxian", "wei", 3, 3, General.Female)
    general.shield = 1
    general:addSkills { "tj072__lingxi", "tj072__zhifou" }
  end
  do
    local general = General:new(extension, "tj103__hezhaoyun", "shu", 4, 4)
    general:addSkills { "tj103__longlin", "tj103__zhendan" }
  end
  do
    local general = General:new(extension, "tj198__weisunshangxiang", "wu", 3, 3, General.Female)
    general:addSkills { "tj198__shuren", "tj198__saran" }
  end
  do
    local general = General:new(extension, "tj264__lvju", "wu", 4, 4)
    general:addSkills { "tj264__zhengyue" }
  end
  do
    local general = General:new(extension, "tj066__mouyujin", "wei", 4, 4)
    general:addSkills { "tj066__zhenjun", "tj066__suwu" }
  end
  do
    local general = General:new(extension, "tj006__jiexuchu", "wei", 4, 4)
    general:addSkills { "tj006__luoyi", "tj006__suwei" }
  end
  do
    local general = General:new(extension, "tj188__moulvmeng", "wu", 4, 4)
    general:addSkills { "tj188__hengye", "tj188__yingbo" }
  end
  do
    local general = General:new(extension, "tj106__jiehuangyueying", "shu", 3, 3, General.Female)
    general:addSkills { "tj106__jizhi", "tj106__linglong", "tj106__qiaojiang" }
  end
  do
    local general = General:new(extension, "tj360__zhangshiping", "qun", 3, 3)
    general:addSkills { "tj360__binji", "tj360__zangmao" }
  end
  do
    local general = General:new(extension, "tj005__jiezhangliao", "wei", 4, 4)
    general:addSkills { "tj005__tuxi", "tj005__dengfeng" }
  end
  do
    local general = General:new(extension, "tj008__mouzhenji", "wei", 3, 3, General.Female)
    general:addSkills { "tj008__luoshen", "tj008__qingguo" }
  end
  do
    local general = General:new(extension, "tj218__moupanzhangmazhong", "wu", 4, 4)
    general:addSkills { "tj218__duodao", "tj218__anjian" }
  end
  do
    local general = General:new(extension, "tj232__jiesunhao", "wu", 5, 5)
    general:addSkills { "tj232__canshi", "tj232__chouhai", "tj232__guiming" }
  end
  do
    local general = General:new(extension, "tj280__moujiaxu", "qun", 3, 3)
    general:addSkills { "tj280__sushen", "tj280__fumou" }
    general:addRelatedSkills { "tj280__rushi" }
  end
  do
    local general = General:new(extension, "tj195__mouluxun", "wu", 3, 3)
    general:addSkills { "tj195__juanmou", "tj195__zhanyan" }
  end
  do
    local general = General:new(extension, "tj055__mengda", "wei", 4, 4)
    general:addSkills { "tj055__libang", "tj055__goude" }
  end
  do
    local general = General:new(extension, "tj134__zhoucang", "shu", 4, 4)
    general:addSkills { "tj134__zhongyong", "tj134__daopu" }
  end
  do
    local general = General:new(extension, "tj304__mouguotufengji", "qun", 3, 3)
    general:addSkills { "tj304__jigong", "tj304__shifei", "tj304__chengshi" }
  end
  do
    local general = General:new(extension, "tj223__jiezhuranzhuhuan", "wu", 4, 4)
    general:addSkills { "tj223__danshou", "tj223__fenli" }
  end
  do
    local general = General:new(extension, "tj273__lediaochan", "qun", 3, 3, General.Female)
    general:addSkills { "tj273__tanban", "tj273__diou", "tj273__jiayin" }
  end
  do
    local general = General:new(extension, "tj178__wenyuan", "shu", 3, 3, General.Female)
    general:addSkills { "tj178__kengqiang", "tj178__kuichi", "tj178__shangjue" }
    general:addRelatedSkills { "tj178__kunli" }
  end
  do
    local general = General:new(extension, "tj146__guansuo", "shu", 4, 4)
    general:addSkills { "tj146__zhengnan", "tj146__xiefang" }
    general:addRelatedSkills { "tj146__wusheng", "tj146__dangxian", "tj146__zhiman" }
  end
  -- tj203__moutaishici：旧牌面的版本已撤下（原在 fk-tujian/retired/，2026-12-14 归档到 sanguosha/_archive/fk-tujian/retired-part01/），现行版本在 part10
  do
    local general = General:new(extension, "tj070__mousimashi", "wei", 3, 3)
    general:addSkills { "tj070__jinglve", "tj070__zhenrao", "tj070__quanbian" }
  end
  do
    local general = General:new(extension, "tj143__weizhangxingcai", "shu", 3, 3, General.Female)
    general:addSkills { "tj143__huangnu", "tj143__xiankuang" }
  end
  do
    local general = General:new(extension, "tj356__qicaocao", "qun", 4, 4)
    general:addSkills { "tj356__zhenglve", "tj356__huilie" }
    general:addRelatedSkills { "tj356__pingrong" }
  end
  do
    local general = General:new(extension, "tj363__huangfusong", "qun", 4, 4)
    general:addSkills { "tj363__shice", "tj363__podai" }
  end
  do
    local general = General:new(extension, "tj050__mouguanqiujian", "wei", 4, 4)
    general:addSkills { "tj050__gance", "tj050__zhengrong", "tj050__qingce" }
  end
  do
    local general = General:new(extension, "tj091__chenlin", "wei", 4, 4)
    general:addSkills { "tj091__yaozuo", "tj091__zhuanwen", "tj091__bifa" }
  end
  do
    local general = General:new(extension, "tj107__shiweiyan", "shu", 4, 4)
    general.shield = 2
    general:addSkills { "tj107__zhongao", "tj107__yinzhan", "tj107__zhuangshi" }
    general:addRelatedSkills { "tj107__kuanggu", "tj107__kunfen" }
  end
  Fk:loadTranslationTable{
    ["tj173__liutan"] = "柳婒",
    ["#tj173__liutan"] = "维情所止",
    ["designer:tj173__liutan"] = "图鉴",
    ["tj252__lukai"] = "陆凯",
    ["#tj252__lukai"] = "雷骁斥遒",
    ["designer:tj252__lukai"] = "图鉴",
    ["tj258__tenggongzhu"] = "滕公主",
    ["#tj258__tenggongzhu"] = "战场荣耀",
    ["designer:tj258__tenggongzhu"] = "图鉴",
    ["tj093__weifeng"] = "魏讽",
    ["#tj093__weifeng"] = "趁浪逐波",
    ["designer:tj093__weifeng"] = "图鉴",
    ["tj001__mocaocao"] = "魔曹操",
    ["#tj001__mocaocao"] = "一目窥九州",
    ["designer:tj001__mocaocao"] = "图鉴",
    ["tj076__jiachong"] = "贾充",
    ["#tj076__jiachong"] = "始作俑者",
    ["designer:tj076__jiachong"] = "图鉴",
    ["tj072__caoxian"] = "曹宪",
    ["#tj072__caoxian"] = "蝶步韶华",
    ["designer:tj072__caoxian"] = "图鉴",
    ["tj103__hezhaoyun"] = "合赵云",
    ["#tj103__hezhaoyun"] = "北伐之柱",
    ["designer:tj103__hezhaoyun"] = "图鉴",
    ["tj198__weisunshangxiang"] = "威孙尚香",
    ["#tj198__weisunshangxiang"] = "巽荷绽情",
    ["designer:tj198__weisunshangxiang"] = "图鉴",
    ["tj264__lvju"] = "吕据",
    ["#tj264__lvju"] = "仗钺征镇",
    ["designer:tj264__lvju"] = "图鉴",
    ["tj066__mouyujin"] = "谋于禁",
    ["#tj066__mouyujin"] = "豨诀泪陨",
    ["designer:tj066__mouyujin"] = "图鉴",
    ["tj006__jiexuchu"] = "界许褚",
    ["#tj006__jiexuchu"] = "龙腾虎跃",
    ["designer:tj006__jiexuchu"] = "图鉴",
    ["tj188__moulvmeng"] = "谋吕蒙",
    ["#tj188__moulvmeng"] = "诡识渐近",
    ["designer:tj188__moulvmeng"] = "图鉴",
    ["tj106__jiehuangyueying"] = "界黄月英",
    ["#tj106__jiehuangyueying"] = "智飞巧绘",
    ["designer:tj106__jiehuangyueying"] = "图鉴",
    ["tj360__zhangshiping"] = "张世平",
    ["#tj360__zhangshiping"] = "慷赀桃园",
    ["designer:tj360__zhangshiping"] = "图鉴",
    ["tj005__jiezhangliao"] = "界张辽",
    ["#tj005__jiezhangliao"] = "奋勇破敌",
    ["designer:tj005__jiezhangliao"] = "图鉴",
    ["tj008__mouzhenji"] = "谋甄姬",
    ["#tj008__mouzhenji"] = "明珠耀躯",
    ["designer:tj008__mouzhenji"] = "图鉴",
    ["tj218__moupanzhangmazhong"] = "谋潘璋&马忠",
    ["#tj218__moupanzhangmazhong"] = "手足破敌",
    ["designer:tj218__moupanzhangmazhong"] = "图鉴",
    ["tj232__jiesunhao"] = "界孙皓",
    ["#tj232__jiesunhao"] = "翠琉金阙",
    ["designer:tj232__jiesunhao"] = "图鉴",
    ["tj280__moujiaxu"] = "谋贾诩",
    ["#tj280__moujiaxu"] = "晦谋独善",
    ["designer:tj280__moujiaxu"] = "图鉴",
    ["tj195__mouluxun"] = "谋陆逊",
    ["#tj195__mouluxun"] = "渊谋谦略",
    ["designer:tj195__mouluxun"] = "图鉴",
    ["tj055__mengda"] = "孟达",
    ["#tj055__mengda"] = "蛇心吞象",
    ["designer:tj055__mengda"] = "图鉴",
    ["tj134__zhoucang"] = "周仓",
    ["#tj134__zhoucang"] = "忠贯白日",
    ["designer:tj134__zhoucang"] = "图鉴",
    ["tj304__mouguotufengji"] = "谋郭图逢纪",
    ["#tj304__mouguotufengji"] = "曲辞谄媚",
    ["designer:tj304__mouguotufengji"] = "图鉴",
    ["tj223__jiezhuranzhuhuan"] = "界朱然朱桓",
    ["#tj223__jiezhuranzhuhuan"] = "双朱合剑",
    ["designer:tj223__jiezhuranzhuhuan"] = "图鉴",
    ["tj273__lediaochan"] = "乐貂蝉",
    ["#tj273__lediaochan"] = "月下翩跹",
    ["designer:tj273__lediaochan"] = "图鉴",
    ["tj178__wenyuan"] = "文鸳",
    ["#tj178__wenyuan"] = "秋风飒爽",
    ["designer:tj178__wenyuan"] = "图鉴",
    ["tj146__guansuo"] = "关索",
    ["#tj146__guansuo"] = "倜傥孑侠",
    ["designer:tj146__guansuo"] = "图鉴",
    ["tj070__mousimashi"] = "谋司马师",
    ["#tj070__mousimashi"] = "督师定淮",
    ["designer:tj070__mousimashi"] = "图鉴",
    ["tj143__weizhangxingcai"] = "威张星彩",
    ["#tj143__weizhangxingcai"] = "帼姿凤舞",
    ["designer:tj143__weizhangxingcai"] = "图鉴",
    ["tj356__qicaocao"] = "起曹操",
    ["#tj356__qicaocao"] = "汉征西将军",
    ["designer:tj356__qicaocao"] = "图鉴",
    ["tj363__huangfusong"] = "皇甫嵩",
    ["#tj363__huangfusong"] = "铁血柔肠",
    ["designer:tj363__huangfusong"] = "图鉴",
    ["tj050__mouguanqiujian"] = "谋毌丘俭",
    ["#tj050__mouguanqiujian"] = "威重忠义",
    ["designer:tj050__mouguanqiujian"] = "图鉴",
    ["tj091__chenlin"] = "陈琳",
    ["#tj091__chenlin"] = "翰墨丹青",
    ["designer:tj091__chenlin"] = "图鉴",
    ["tj107__shiweiyan"] = "势魏延",
    ["#tj107__shiweiyan"] = "赤瞳狼啸",
    ["designer:tj107__shiweiyan"] = "图鉴",
  }
end
