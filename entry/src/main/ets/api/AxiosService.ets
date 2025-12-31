import axios,{ AxiosError, AxiosResponse, InternalAxiosRequestConfig } from '@ohos/axios'
import { GetUserUseInfoParams, loginParams } from '../bean/TypeBean';

const APP_NAME = '垃圾分类管家';
interface CancelAccountPayload {
  app_name: string;
  open_id: string;
}

// 创建Axios实例
export const instance = axios.create({
  // 请求基地址（注意不要带多余的 @ 符号）
  baseURL: 'http://rubbish.yuanlikj.cn',
  timeout: 100000,
});

// 请求拦截器  发请求之前进入这里
instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  // 打印请求信息用于调试
  const baseURL = config.baseURL || instance.defaults.baseURL || '';
  const url = config.url || '';
  const fullUrl = baseURL ? `${baseURL}${url}` : url;
  console.log('[请求拦截器] baseURL:', baseURL);
  console.log('[请求拦截器] url:', url);
  console.log('[请求拦截器] 完整URL:', fullUrl);
  console.log('[请求拦截器] 请求参数:', config.params);
  console.log('[请求拦截器] 请求方法:', config.method);
  
  // 如果 baseURL 为空且 url 不是完整 URL，提示错误
  if (!baseURL && url && !url.startsWith('http://') && !url.startsWith('https://')) {
    console.error('[请求拦截器] 警告: baseURL 未设置，可能导致请求失败');
  }
  
  return config;
}, (error: AxiosError) => {
  console.log('请求拦截器err', error)
  return Promise.reject(error);
});

// 响应拦截器
instance.interceptors.response.use((response: AxiosResponse) => {

  return response.data;
}, (error: AxiosError) => {
  console.log('响应拦截器err', error)
  return Promise.reject(error);
})
// QQ登录
export function getLogin(params:loginParams) {
  return instance({
    url: 'harmonyos.pub_qq_login',
    baseURL: "http://query.csweimei.cn/app/",
    method: "get",
    params: params
  })
}

// 华为登录
export function getHuaweiLogin(params: loginParams) {
  return instance({
    url: 'harmonyos.pub_hw_login',
    baseURL: "http://query.csweimei.cn/app/",
    method: "get",
    params: params
  })
}
// 更新用户使用信息
export async function updateUserInfoOther(params: GetUserUseInfoParams) {
  return instance({
    url: 'http://bir.dreamyin.cn/home/add',
    method: 'post',
    data: params
  });
}
// 微信登录
export function getWXLogin(params: loginParams) {
  return instance({
    url: 'harmonyos.pub_wechat_login',
    baseURL: "http://query.csweimei.cn/app/",
    method: "get",
    params: params
  })
}

export function cancelAccount(openId: string) {
  const payload: CancelAccountPayload = {
    app_name: APP_NAME,
    open_id: openId
  };
  return instance({
    url: 'harmonyos.pub_logout',
    baseURL: "http://query.csweimei.cn/app/",
    method: "post",
    data: payload
  })
}

