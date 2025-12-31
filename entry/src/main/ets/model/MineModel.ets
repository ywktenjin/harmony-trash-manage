import { ImageTitleBean } from "../bean/TypeBean";

// 功能
export const functionArray: ImageTitleBean[] = [
  {id: 1, label: '会员', icon: $r('app.media.mine_vip'),},
  {id: 2, label: '设置', icon: $r('app.media.mine_setting'),},
  {id: 3, label: '回收站', icon: $r('app.media.mine_recycle'),},
  {id: 4, label: '数据备份', icon: $r('app.media.mine_backup'),}
]

//  设置
export const settingArray: ImageTitleBean[] = [
  {id: 1, label: '意见反馈', icon: $r('app.media.setting_feedback'),},
  {id: 2, label: '分享', icon: $r('app.media.setting_share'),},
  {id: 3, label: '版本说明', icon: $r('app.media.setting_version'),},
  {id: 4, label: '注销账号', icon: $r('app.media.setting_logoff'),},
  {id: 5, label: '隐私政策', icon: $r('app.media.setting_privacy'),},
  {id: 6, label: '联系我们', icon: $r('app.media.setting_contact_us'),}
]

// 会员特权轮播图
export const vipBannerArray: ImageTitleBean[] = [
  {id: 1, label: '文件扫描', icon: $r('app.media.banner_a'), explanation: '文字识别／文字翻译／文件排版／表格识别'},
  {id: 2, label: '格式转换', icon: $r('app.media.banner_b'), explanation: 'docx/pptx/xlxs/txt/pdf/jpg/html'},
  {id: 3, label: '图像识别', icon: $r('app.media.banner_c'), explanation: '植物／动物／菜品／地标／货币等信息识别'}
]

// 会员享有特权
export const vipPrivilegeArray: ImageTitleBean[] = [
  {id: 1, label: '证件扫描', icon: $r('app.media.privilege_a'),},
  {id: 2, label: '图像识别', icon: $r('app.media.privilege_b'),},
  {id: 3, label: '格式转换', icon: $r('app.media.privilege_c'),},
  {id: 4, label: '格式转换', icon: $r('app.media.privilege_d'),},
  {id: 1, label: '表格识别', icon: $r('app.media.privilege_e'),},
  {id: 2, label: '文件排版', icon: $r('app.media.privilege_f'),},
  {id: 3, label: '文字翻译', icon: $r('app.media.privilege_g'),},
  {id: 4, label: '去广告', icon: $r('app.media.privilege_h'),}
]