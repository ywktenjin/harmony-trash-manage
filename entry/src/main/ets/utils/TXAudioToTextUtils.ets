import axios, { AxiosError, AxiosResponse, InternalAxiosRequestConfig } from "@ohos/axios";
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { QCloud } from "qcloudfileflash";
import fs from '@ohos.file.fs';
import { BusinessError } from "@kit.BasicServicesKit";
import { PreferencesUtil } from "@pura/harmony-utils";


const Tencent_Appid: string = "Tencent_Appid";
const Tencent_SecretId: string = "Tencent_SecretId";
const Tencent_SecretKey: string = "Tencent_SecretKey";

export interface TencentBean {
  Tencent_Appid: string,
  Tencent_SecretId: string
  Tencent_SecretKey: string
}

export interface AudioIdentifyResultA {
  Data: object,
  RequestId: string
}

export interface ResultData1{
  userPhone?: string,
  appName?: string
}


//voiceChangeData
export interface voiceChangeDataParams {
  TaskId: number
  Status: number
  StatusStr: string
  Result: string
  ErrorMsg: string
  ResultDetail: null
}

// 创建Axios实例
export const instance = axios.create({
  // 请求基地址
  baseURL: '',

  timeout: 3000,
});

// 添加请求拦截器  发请求之前进入这里
instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  // 对请求数据做点什么
  console.info("AxiosRequest.url:" + JSON.stringify(config.url));
  console.info("AxiosRequest.params:" + JSON.stringify(config.params));
  console.info("AxiosRequest.data:" + JSON.stringify(config.data))
  console.info("AxiosRequest.method:" + JSON.stringify(config.method))
  return config;
}, (error: AxiosError) => {
  // 对请求错误做些什么
  return Promise.reject(error);
});


// 添加响应拦截器
instance.interceptors.response.use((response: AxiosResponse) => {
  // 对响应数据做点什么
  console.info("AxiosResponse.data:" + JSON.stringify(response.data));
  return response.data;
}, (error: AxiosError) => {
  // 请求失败进入这里
  // 这里可以根据自己的业务逻辑进行修改 比如判断错误码进行错误提示 401 404 等等
  const res = error.response?.data as object;
  console.info("AxiosResponse.error:" + JSON.stringify(error));
  if (res) {

  }
  return Promise.reject(error)
});




/**
 * 获取腾讯信息
 * @returns
 */
export function GetTencentInfo() {
  return instance({
    url: 'http://token.csweimei.cn/orc/PostTencentData',
    method: 'POST',
    data: "?appname:" + "超级录音转文字",
  })
    .then((res: AxiosResponse) => {
      let data = JSON.parse(JSON.stringify(res)) as TencentBean;
      PreferencesUtil.putSync(Tencent_Appid, data.Tencent_Appid)
      PreferencesUtil.putSync(Tencent_SecretId, data.Tencent_SecretId)
      PreferencesUtil.putSync(Tencent_SecretKey, data.Tencent_SecretKey)
    })
}


export function readFileInChunks(filePath: string): ArrayBuffer | undefined {
  try {
    // 1. 获取文件信息（总大小）
    const stat = fs.statSync(filePath);
    const fileSize = stat.size;

    // 2. 打开文件
    const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);

    // 3. 创建总缓冲区
    const totalBuffer = new ArrayBuffer(fileSize);
    const totalUint8Array = new Uint8Array(totalBuffer);

    // 4. 分块读取配置
    let offset = 0;
    const chunkSize = 4096; // 分块大小（单位：字节）

    while (offset < fileSize) {
      const currentChunkSize = Math.min(chunkSize, fileSize - offset);
      const chunkBuffer = new ArrayBuffer(currentChunkSize);

      // 5. 逐块读取到临时缓冲区
      fs.readSync(file.fd, chunkBuffer, { offset });

      // 6. 合并到总缓冲区
      const chunkUint8 = new Uint8Array(chunkBuffer);
      totalUint8Array.set(chunkUint8, offset);

      offset += currentChunkSize;
    }

    // 7. 关闭文件描述符
    fs.closeSync(file.fd);

    return totalBuffer;
  } catch (error) {
    console.error(`Error: ${JSON.stringify(error as BusinessError)}`);
    return undefined;
  }
}

// 处理音频识别结果，移除时间戳信息
export function processAudioResult(rawResult: string): string {
  // 移除所有时间戳格式的内容 [数字:数字,数字:数字] 或 [数字:数字.数字,数字:数字.数字]
  // 这个正则表达式更加健壮，可以处理整数和小数的时间戳
  let processedResult = rawResult.replace(/\[\d+:\d+(?:\.\d+)?,\d+:\d+(?:\.\d+)?\]\s*/g, '');

  // 移除多余的空格和换行符，将多个连续空格替换为单个空格
  processedResult = processedResult.replace(/\s+/g, ' ').trim();

  return processedResult;
}

export async function AudioToText(audioPath: string): Promise<string> {
  // Loading.show({
  //   msg: "正在识别中...",
  //   state:LoadingState.loading
  // })

  let builder = new QCloud.FileFlash.Builder()
  builder.appID = PreferencesUtil.getSync(Tencent_Appid,"") as  string
  builder.secretID = PreferencesUtil.getSync(Tencent_SecretId,"") as  string
  builder.secretKey = PreferencesUtil.getSync(Tencent_SecretKey,"") as  string
  builder.token = ''
  builder.setApiParam(QCloud.FileFlash.kEngineType, '16k_zh')
  builder.setApiParam(QCloud.FileFlash.kVoiceFormat, 'aac')
  builder.setApiParam(QCloud.FileFlash.kFilterDirty, '0')
  builder.setApiParam(QCloud.FileFlash.kFilterModal, '0')
  builder.setApiParam(QCloud.FileFlash.kFilterPunc, '0')
  builder.setApiParam(QCloud.FileFlash.kConvertNumMode, '0')
  builder.setApiParam(QCloud.FileFlash.kWordInfo, '0')

  try {
    console.debug("builder:" + audioPath)
    //将沙箱文件转成ArrayBuffer
    let v = readFileInChunks(audioPath)
    let result = await builder.build(v).task
    console.debug("builder:" + result)

    let resultData = JSON.parse(result) as ResultData
    // 添加空值检查
    if (resultData.flash_result && resultData.flash_result.length > 0) {
      let resultTxt = resultData.flash_result[0].text as string
      console.debug("builder:" + resultTxt)
      return resultTxt
    } else {
      console.debug("flash_result is empty or undefined")
      return "识别失败"
    }
  } catch (e) {
    console.debug("builder:" + e)
    return "识别失败"
  }
}

export interface  ResultData {
  request_id?: string
  code?: number
  message?: string
  audio_duration?: number
  flash_result?: Flash_result[]
}

export interface Flash_result {
  text?: string
  channel_id?: number
}



