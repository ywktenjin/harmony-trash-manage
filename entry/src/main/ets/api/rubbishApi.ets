import { instance } from './AxiosService';
import { BaseResult, CorrelationEntity, TestQuestionEntity, TestResultItem, StateEntity, AnswerListEntity } from './types';
import { CITY_STORAGE_KEY } from '../common/StorageKeys';
import { AxiosError, AxiosResponse } from '@ohos/axios';

/**
 * 获取当前选中的城市
 * @returns 城市名称（去掉"市"后缀）
 */
function getCurrentCity(): string {
  const city = AppStorage.get<string>(CITY_STORAGE_KEY) || '长沙市';
  // 去掉"市"后缀，如果城市名以"市"结尾
  return city.endsWith('市') ? city.slice(0, -1) : city;
}

/**
 * 根据关键字查出相关的垃圾
 * @param keywords 关键字
 * @param city 城市（可选，如果不传则使用当前选中的城市）
 * @returns 返回关联实体列表
 */
export async function GetRubbishByKeywords(
  keywords: string,
  city?: string
): Promise<BaseResult<Array<CorrelationEntity>>> {
  // 如果没有传入城市，则使用当前选中的城市
  const cityParam = city || getCurrentCity();
  
  console.log('GetRubbishByKeywords 调用参数:', {
    keywords: keywords,
    city: cityParam,
    baseURL: instance.defaults.baseURL || '未设置'
  });
  
  const url = '/Home/GetRubbishByKeywords';
  const fullUrl = instance.defaults.baseURL ? `${instance.defaults.baseURL}${url}` : url;
  console.log('完整请求URL:', fullUrl);
  console.log('请求参数:', { city: cityParam, keywords: keywords });
  
  try {
    // 响应拦截器已经返回了 response.data，所以最终得到的就是 BaseResult
    // 明确指定返回类型，避免隐式 any
    const responseResult: BaseResult<Array<CorrelationEntity>> = await instance.get(url, {
      params: {
        city: cityParam,
        keywords: keywords
      }
    }) as BaseResult<Array<CorrelationEntity>>;
    const response: BaseResult<Array<CorrelationEntity>> = responseResult;
    
    // 打印原始响应，便于调试
    console.log('[GetRubbishByKeywords] 原始响应:', JSON.stringify(response, null, 2));
    console.log('[GetRubbishByKeywords] 响应类型:', typeof response);
    console.log('[GetRubbishByKeywords] response.code:', response?.code);
    console.log('[GetRubbishByKeywords] response.message:', response?.message);
    console.log('[GetRubbishByKeywords] response.data:', response?.data);
    
    // 确保响应格式正确
    if (!response || typeof response !== 'object') {
      console.error('[GetRubbishByKeywords] 响应格式错误:', response);
      // 返回一个默认的错误响应
      return {
        code: -1,
        message: '响应格式错误',
        data: []
      } as BaseResult<Array<CorrelationEntity>>;
    }
    
    // 处理两种响应格式：
    // 1. 标准格式：{ code: 200, message: 'success', data: [...] }
    // 2. 简化格式：{ data: [...] } （没有 code 和 message）
    // 如果只有 data 属性，认为是成功的响应，添加默认的 code 和 message
    if (response.data && Array.isArray(response.data) && (response.code === undefined || response.code === null)) {
      // 简化格式，添加默认的 code 和 message
      return {
        code: 200,
        message: 'success',
        data: response.data
      } as BaseResult<Array<CorrelationEntity>>;
    }
    
    return response;
  } catch (error) {
    console.error('[GetRubbishByKeywords] 请求异常:', error);
    // 获取错误消息
    let errorMessage = '请求失败';
    if (error instanceof AxiosError && error.message) {
      errorMessage = error.message;
    } else if (error instanceof Error && error.message) {
      errorMessage = error.message;
    }
    // 返回一个默认的错误响应
    return {
      code: -1,
      message: errorMessage,
      data: []
    } as BaseResult<Array<CorrelationEntity>>;
  }
}

/**
 * 获取垃圾分类测试题
 * @param userId 用户 ID
 * @param city 可选城市，默认使用当前城市
 */
export async function GetQuestionByCity(
  userId: string,
  city?: string
): Promise<BaseResult<Array<TestQuestionEntity>>> {
  const cityParam = city || getCurrentCity();
  const url = '/Home/getQuestionByCity';

  console.log('[GetQuestionByCity] 请求参数:', { city: cityParam, userId });

  try {
    const responseResult = await instance.get(url, {
      params: {
        city: cityParam,
        userid: userId
      }
    }) as BaseResult<Array<TestQuestionEntity>>;
    const response: BaseResult<Array<TestQuestionEntity>> = responseResult;

    console.log('[GetQuestionByCity] 原始响应:', JSON.stringify(response, null, 2));

    if (!response || typeof response !== 'object') {
      console.error('[GetQuestionByCity] 响应格式错误:', response);
      return {
        code: -1,
        message: '响应格式错误',
        data: []
      };
    }

    if (response.data && Array.isArray(response.data) && (response.code === undefined || response.code === null)) {
      return {
        code: 200,
        message: 'success',
        data: response.data
      };
    }

    return response;
  } catch (error) {
    console.error('[GetQuestionByCity] 请求异常:', error);
    let errorMessage = '请求失败';
    if (error instanceof AxiosError && error.message) {
      errorMessage = error.message;
    } else if (error instanceof Error && error.message) {
      errorMessage = error.message;
    }
    return {
      code: -1,
      message: errorMessage,
      data: []
    };
  }
}

/**
 * 记录测试题目的结果
 * @param resultList 测试结果列表
 */
export async function AddResult(
  resultList: Array<TestResultItem>
): Promise<BaseResult<StateEntity>> {
  const url = '/Home/addresult';

  console.log('[AddResult] 请求参数:', JSON.stringify(resultList, null, 2));

  try {
    const responseResult = await instance.post(url, resultList) as BaseResult<StateEntity>;
    const response: BaseResult<StateEntity> = responseResult;

    console.log('[AddResult] 原始响应:', JSON.stringify(response, null, 2));

    if (!response || typeof response !== 'object') {
      console.error('[AddResult] 响应格式错误:', response);
      return {
        code: -1,
        message: '响应格式错误',
        data: {} as StateEntity
      };
    }

    if (response.data && (response.code === undefined || response.code === null)) {
      return {
        code: 200,
        message: 'success',
        data: response.data
      };
    }

    return response;
  } catch (error) {
    console.error('[AddResult] 请求异常:', error);
    let errorMessage = '请求失败';
    if (error instanceof AxiosError && error.message) {
      errorMessage = error.message;
    } else if (error instanceof Error && error.message) {
      errorMessage = error.message;
    }
    return {
      code: -1,
      message: errorMessage,
      data: {} as StateEntity
    };
  }
}

/**
 * 根据用户ID和关卡获取测试结果列表
 * @param userid 用户ID
 * @param level 关卡（1/2/3）
 */
export async function GetResultByUserID(
  userid: string,
  level: number
): Promise<BaseResult<Array<AnswerListEntity>>> {
  const url = '/Home/GetResultByUserID';

  console.log('[GetResultByUserID] 请求参数:', { userid, level });

  try {
    const responseResult = await instance.get(url, {
      params: {
        userid: userid,
        level: level
      }
    }) as BaseResult<Array<AnswerListEntity>>;
    const response: BaseResult<Array<AnswerListEntity>> = responseResult;

    console.log('[GetResultByUserID] 原始响应:', JSON.stringify(response, null, 2));

    if (!response || typeof response !== 'object') {
      console.error('[GetResultByUserID] 响应格式错误:', response);
      return {
        code: -1,
        message: '响应格式错误',
        data: []
      };
    }

    if (response.data && Array.isArray(response.data) && (response.code === undefined || response.code === null)) {
      return {
        code: 200,
        message: 'success',
        data: response.data
      };
    }

    return response;
  } catch (error) {
    console.error('[GetResultByUserID] 请求异常:', error);
    let errorMessage = '请求失败';
    if (error instanceof AxiosError && error.message) {
      errorMessage = error.message;
    } else if (error instanceof Error && error.message) {
      errorMessage = error.message;
    }
    return {
      code: -1,
      message: errorMessage,
      data: []
    };
  }
}

