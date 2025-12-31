import { ShareReportData } from '../utils/ShareReportTypes';

// 定义导航参数接口
export interface NavParams {
  itemId?: string;
  itemWageName?: string;
  itemWage?: string; // 工资值，用于显示
  itemWageId?: string; // 工资ID，用于提交
  fromPage?: string; // 来源页面标识
  selectedImage?: string; // 选中的图片地址（单张，兼容旧代码）
  selectedImages?: string[]; // 选中的图片地址数组（多张）
  shareData?: ShareReportData;
  hideIncome?: boolean;
}

// 全局状态管理对象
export class GlobalStates {
  private static navParams: NavParams = {};
  
  // 设置导航参数
  static setNavParams(params: NavParams): void {
    GlobalStates.navParams = params;
  }
  // 获取导航参数
  static getNavParams(): NavParams {
    return GlobalStates.navParams;
  }
  
  // 清除导航参数
  static clearNavParams(): void {
    GlobalStates.navParams = {};
  }
}
