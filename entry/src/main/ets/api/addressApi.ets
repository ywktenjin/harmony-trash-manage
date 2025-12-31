import { instance } from './AxiosService';
import { BaseResult, StateEntity, AddressListEntity, AddressEntity, DeleteAddrParams, SetDefaultAddrParams, AddAddrParams, EditAddrParams, BackendAddAddrParams, BackendEditAddrParams } from './types';
import { AxiosError } from '@ohos/axios';

// 将前端字段转换为后端字段
function convertToBackendAddParams(params: AddAddrParams): BackendAddAddrParams {
  return {
    userid: params.userid,
    receiver: params.name,
    tel: params.phone,
    area: `${params.province}${params.city}`, // 将省和市组合成地区
    detailaddr: params.address
  };
}

// 将前端字段转换为后端字段（编辑）
function convertToBackendEditParams(params: EditAddrParams): BackendEditAddrParams {
  return {
    id: params.id,
    userid: params.userid,
    receiver: params.name,
    tel: params.phone,
    area: `${params.province}${params.city}`, // 将省和市组合成地区
    detailaddr: params.address
  };
}

// 后端响应的原始格式（可能包含 msg 字段）
interface RawResponse {
  code?: number;
  msg?: string;
  message?: string;
  data?: ESObject;
}

// 处理响应格式，将后端的响应格式转换为标准的 BaseResult 格式
function normalizeResponse<T>(response: RawResponse, defaultData: T): BaseResult<T> {
  if (!response || typeof response !== 'object') {
    return {
      code: -1,
      message: '响应格式错误',
      data: defaultData
    };
  }

  const resultCode = response.code;
  const resultMessage = response.msg || response.message || '';
  // code: 0 或 code: 200 都表示成功
  const isSuccess = resultCode === 0 || resultCode === 200;

  return {
    code: isSuccess ? 200 : (resultCode || -1),
    message: resultMessage || (isSuccess ? '操作成功' : '操作失败'),
    data: (response.data !== undefined ? response.data : defaultData) as T
  };
}

/**
 * 获取收货地址列表
 * @param userid 用户ID
 * @returns 返回地址列表
 */
export async function GetAddrListByUserid(
  userid: string
): Promise<BaseResult<AddressListEntity>> {
  const url = '/order/GetAddrListByUserid';

  console.log('[GetAddrListByUserid] 请求参数:', { userid });

  try {
    const responseResult: ESObject = await instance.get(url, {
      params: {
        userid: userid
      }
    });
    const response: ESObject = responseResult;

    console.log('[GetAddrListByUserid] 原始响应:', JSON.stringify(response, null, 2));
    console.log('[GetAddrListByUserid] 响应类型:', typeof response);
    console.log('[GetAddrListByUserid] 是否为数组:', Array.isArray(response));

    // 处理多种响应格式：
    // 1. 直接返回数组：[...]
    if (Array.isArray(response)) {
      return {
        code: 200,
        message: 'success',
        data: response as AddressListEntity
      };
    }

    // 2. 标准格式：{ code: 0/200, msg/message: "...", data: [...] } 或 { data: [...] }
    if (response && typeof response === 'object') {
      const rawResponse = response as RawResponse;
      
      // 如果原始响应有 data 数组，无论是否有 code，都认为是成功
      if (rawResponse.data && Array.isArray(rawResponse.data)) {
        const normalized = normalizeResponse<AddressListEntity>(rawResponse, []);
        // 如果有 code 字段，使用 normalizeResponse 的结果，否则认为成功
        const resultCode = (rawResponse.code === 0 || rawResponse.code === 200) ? 200 : 
                          (rawResponse.code !== undefined && rawResponse.code !== null) ? rawResponse.code : 200;
        return {
          code: resultCode,
          message: normalized.message || 'success',
          data: rawResponse.data as AddressListEntity
        };
      }

      // 如果没有 data 数组，使用 normalizeResponse
      const normalized = normalizeResponse<AddressListEntity>(rawResponse, []);
      return normalized;
    }

    // 默认返回空数组
    return {
      code: -1,
      message: '响应格式错误',
      data: []
    };
  } catch (error) {
    console.error('[GetAddrListByUserid] 请求异常:', error);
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
 * 删除收货地址
 * @param body 请求体（包含地址ID等信息）
 * @returns 返回操作结果
 */
export async function deleteAddr(
  body: DeleteAddrParams
): Promise<BaseResult<StateEntity>> {
  const url = '/order/deleteAddr';

  console.log('[deleteAddr] 请求参数:', JSON.stringify(body, null, 2));

  try {
    const responseResult = await instance.post(url, body) as RawResponse;
    const response = responseResult;

    console.log('[deleteAddr] 原始响应:', JSON.stringify(response, null, 2));

    return normalizeResponse<StateEntity>(response, {} as StateEntity);
  } catch (error) {
    console.error('[deleteAddr] 请求异常:', error);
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
 * 编辑收货地址
 * @param body 请求体（包含地址信息）
 * @returns 返回操作结果
 */
export async function EditAddr(
  body: EditAddrParams
): Promise<BaseResult<StateEntity>> {
  const url = '/order/EditAddr';

  // 转换为后端字段格式
  const backendParams = convertToBackendEditParams(body);
  console.log('[EditAddr] 前端请求参数:', JSON.stringify(body, null, 2));
  console.log('[EditAddr] 后端请求参数:', JSON.stringify(backendParams, null, 2));

  try {
    const responseResult = await instance.post(url, backendParams) as RawResponse;
    const response = responseResult;

    console.log('[EditAddr] 原始响应:', JSON.stringify(response, null, 2));

    return normalizeResponse<StateEntity>(response, {} as StateEntity);
  } catch (error) {
    console.error('[EditAddr] 请求异常:', error);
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
 * 新增收货地址
 * @param body 请求体（包含地址信息）
 * @returns 返回操作结果
 */
export async function addAddr(
  body: AddAddrParams
): Promise<BaseResult<StateEntity>> {
  const url = '/order/addAddr';

  // 转换为后端字段格式
  const backendParams = convertToBackendAddParams(body);
  console.log('[addAddr] 前端请求参数:', JSON.stringify(body, null, 2));
  console.log('[addAddr] 后端请求参数:', JSON.stringify(backendParams, null, 2));

  try {
    const responseResult = await instance.post(url, backendParams) as RawResponse;
    const response = responseResult;

    console.log('[addAddr] 原始响应:', JSON.stringify(response, null, 2));

    return normalizeResponse<StateEntity>(response, {} as StateEntity);
  } catch (error) {
    console.error('[addAddr] 请求异常:', error);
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
 * 设置默认地址
 * @param body 请求体（包含地址ID等信息）
 * @returns 返回操作结果
 */
export async function SetDefualtByID(
  body: SetDefaultAddrParams
): Promise<BaseResult<StateEntity>> {
  const url = '/order/SetDefualtByID';

  console.log('[SetDefualtByID] 请求参数:', JSON.stringify(body, null, 2));

  try {
    const responseResult = await instance.post(url, body) as RawResponse;
    const response = responseResult;

    console.log('[SetDefualtByID] 原始响应:', JSON.stringify(response, null, 2));

    return normalizeResponse<StateEntity>(response, {} as StateEntity);
  } catch (error) {
    console.error('[SetDefualtByID] 请求异常:', error);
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

