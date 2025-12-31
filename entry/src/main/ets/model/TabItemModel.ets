import { TabItemBean } from "../bean/TypeBean";

// 主页面Tab导航栏
export const TabItems: TabItemBean[] = [
  {label:'首页', icon:$r('app.media.main_home_unselected'), iconSelected:$r('app.media.main_home')},
  {label:'免费领取', icon:$r('app.media.main_receive_unselected'), iconSelected:$r('app.media.main_receive')},
  {label:'我的', icon:$r('app.media.main_mine_unselected'), iconSelected:$r('app.media.main_mine')}
]
