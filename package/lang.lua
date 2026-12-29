-- On-screen text in English and Chinese; selected by store.cfg.lang.
local L = {
  en = {
    city = "Mushroom Kingdom",
    city_missing = "City not found: ",
    lost_fit = 106,
    lost_tail = ": lost",
    wday = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" },
    mon = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" },
    date = function(self, now) return self.wday[now.wday] .. ", " .. self.mon[now.mon] .. " " .. now.day end,
    done_alert = "All done!",
    weather = { clear = "Clear", partly = "Partly", cloudy = "Cloudy", fog = "Fog", drizzle = "Drizzle", rain = "Rain", storm = "Storm", snow = "Snow" },
    tool = { term = "Running", pen = "Editing", read = "Reading", web = "Browsing", team = "Subagent" },
    claude = { idle = "Idle", thinking = "Thinking", model = "Model...", working = "Working", writing = "Writing", waiting = "Needs OK", ask = "Question", done = "Done", error = "Error", compact = "Compacting", background = "Background", cancelled = "Cancelled" },
  },
  zh = {
    city = "蘑菇王国",
    city_missing = "找不到城市 ",
    lost_fit = 66,
    lost_tail = " 天气走丢了",
    wday = { "周日", "周一", "周二", "周三", "周四", "周五", "周六" },
    date = function(self, now) return now.mon .. "月" .. now.day .. "日 " .. self.wday[now.wday] end,
    done_alert = "搞定了",
    weather = { clear = "晴", partly = "多云", cloudy = "阴", fog = "雾", drizzle = "小雨", rain = "雨", storm = "雷雨", snow = "雪" },
    tool = { term = "跑命令", pen = "改代码", read = "翻代码", web = "查网页", team = "派分身" },
    claude = { idle = "空闲", thinking = "思考中", model = "等模型", working = "干活中", writing = "写东西", waiting = "等你确认", ask = "有问题问你", done = "完成啦", error = "出错了", compact = "整理记忆", background = "等后台", cancelled = "取消了" },
  },
}
function L.of(code) return L[code] or L.en end
return L
