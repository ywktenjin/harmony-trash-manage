import { GetRubbishByKeywords } from './rubbishApi';
import { BaseResult, CorrelationEntity } from './types';

/**
 * 使用示例：调用接口并接收返回数据
 */
export class RubbishApiExample {
  
  /**
   * 示例：根据关键字查询垃圾信息（自动使用当前选中的城市）
   * @param keywords 搜索关键字
   * @param city 城市名称（可选，不传则使用当前选中的城市）
   */
  static async searchRubbish(keywords: string, city?: string): Promise<Array<CorrelationEntity>> {
    try {
      // 调用接口（如果不传 city，会自动使用 Home 页面当前选中的城市）
      const response: BaseResult<Array<CorrelationEntity>> = await GetRubbishByKeywords(keywords, city);
      
      // 检查响应状态
      if (response.code === 200 || response.code === 0) {
        // 获取数据列表
        const dataList: Array<CorrelationEntity> = response.data;
        
        // 处理返回的数据
        if (dataList && dataList.length > 0) {
          console.log(`找到 ${dataList.length} 条相关数据`);
          
          // 遍历数据
          dataList.forEach((item: CorrelationEntity, index: number) => {
            console.log(`第 ${index + 1} 条数据:`, {
              id: item.id,
              productName: item.productname,
              price: item.price,
              img: item.img,
              stock: item.stock
            });
            
            // 如果有规格信息
            if (item.spec && item.spec.length > 0) {
              console.log(`规格信息:`, item.spec);
            }
          });
          
          // 返回数据供页面使用
          return dataList;
        } else {
          console.log('未找到相关数据');
          return [];
        }
      } else {
        // 业务错误
        console.error('请求失败:', response.message);
        throw new Error(response.message || '请求失败');
      }
    } catch (error) {
      // 处理错误
      console.error('接口调用失败:', error);
      if (error instanceof Error) {
        throw error;
      } else {
        throw new Error(String(error));
      }
    }
  }
  
  /**
   * 示例：在页面组件中使用（自动使用当前城市）
   */
  static async useInComponent() {
    // 示例调用（不传 city 参数，会自动使用 Home 页面当前选中的城市）
    try {
      const result = await RubbishApiExample.searchRubbish('垃圾桶');
      // 使用返回的数据更新页面状态
      // this.dataList = result;
    } catch (error) {
      // 处理错误，显示提示信息
      console.error('查询失败:', error);
    }
  }
  
  /**
   * 示例：指定城市查询
   */

}

