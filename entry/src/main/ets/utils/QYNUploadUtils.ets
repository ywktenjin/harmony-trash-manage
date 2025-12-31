import axios, { AxiosError, AxiosResponse } from '@ohos/axios';
import { UploadConfig, createMultipartUploadV2Task, UploadFile } from '@qiniu/upload';
import { UploadFileBean, UploadFileResult } from '../bean/TypeBean';


const QYN_SOURCE_URL: string = 'http://wm.csweimei.cn/'


export class QiNiuYunResp {
  token?: string
}

export interface UploadCallBack {
  onSuccess: (data: string) => void;
  onFail: (error: string) => void;
}


/**
 * 七牛云上传工具类
 */
export class QYNUploadUtils {
  /**
   * 获取七牛云上传token
   */
  getUploadToken(): string{
    let str:string = ''
    axios.create({}).get<string, AxiosResponse<string>, null>(
      'http://dubbing.csweimei.cn/upload/YuanLiToken')
      .then((response: AxiosResponse<string>) => {
        console.info(JSON.stringify(response.data));
        let bean: QiNiuYunResp = JSON.parse(JSON.stringify(response.data))
        console.info(`uploadFile token：${bean.token}`)
        str = String(bean.token)
        return str
      })
      .catch((error: AxiosError) => {
        console.info(JSON.stringify(error));
        return ''
      });
    console.info(`uploadFile token：${str}`)
    return str;
  }

  getTimeSim(): string {
    const timestamp = Date.now(); // 毫秒级时间戳
    const secondsTimestamp = Math.floor(timestamp / 1000); // 转换为秒级
    console.error(`payUtils-时间戳: ${secondsTimestamp} `);
    return String(secondsTimestamp)
  }

  static uploadFile(context: Context, filePath: string, uploadCallBack: UploadCallBack) {
    const uploadConfig: UploadConfig = {
      tokenProvider: () => {
        return new Promise((resolve) => {
          axios.create({}).get<string, AxiosResponse<string>, null>(
            'http://dubbing.csweimei.cn/upload/YuanLiToken')
            .then((response: AxiosResponse<string>) => {
              console.info(JSON.stringify(response.data));
              let bean: QiNiuYunResp = JSON.parse(JSON.stringify(response.data))
              console.info(`uploadFile token：${bean.token}`)
              resolve(String(bean.token))
            })
            .catch((error: AxiosError) => {
              console.info(JSON.stringify(error));
            });

        })
      },
      // apiServerUrl:'wm.csweimei.cn/fileChange/',
      // tokenProvider:()=>Promise.resolve(this.token),
      // key:"",
      // uploadHosts:'wm.csweimei.cn/fileChange/', //服务器 URL，默认为 api.qiniu.com，专有云根据情况填写。不是上传域名公有云不传
      protocol: 'HTTPS', //protocol：HTTP 协议，默认 HTTPS。
      logLevel: 'INFO'//logLevel：日志级别，默认为 NONE，不输出任何日志。
    }
    // 创建上传数据
    // const fileData = UploadFile.fromPath('/data/storage/xxx.pdf')
    const fileData: UploadFile = UploadFile.fromPath(filePath)

    //生成时间戳
    let timestamp = Math.floor(Date.now()/1000)

    // 从文件路径中提取文件名（含后缀）
    let fileName = filePath.substring(filePath.lastIndexOf('/') + 1);
    // 获取文件后缀（无后缀时返回空字符串）,如 pdf
    let extension = fileName.lastIndexOf('.') >= 0 ? fileName.substring(fileName.lastIndexOf('.') + 1) : '';
    let uploadName = extension ? `${timestamp}.${extension}` : `${timestamp}`;
    console.info(`uploadFile 上传文件名：${uploadName}`)


    //存放路径格式为：软件首字母缩写+/+文件路径
    //例：文档转换器 上传格式为：wdzhq/文件路径

    //fileChange/wdzhq/xxxxx.pdf

    const key = 'fileChange/wdzhq/' +  uploadName

    console.info(`uploadFile 上传文件路径：${key}`)

    fileData.key = key;
    // const fileData: FileData = { type: 'string', data: 'content1111111' }


    // 创建分片上传任务
    const multipartUploadTask = createMultipartUploadV2Task(context, fileData, uploadConfig)
    // const multipartUploadTask = createDirectUploadTask( context, fileData, uploadConfig)
    // 设置进度回调函数
    multipartUploadTask.onProgress((context) => {
      // 处理进度回调
      console.info(`uploadFile onProgress=${JSON.stringify(context)}`)
    })
    // 设置完成回调函数
    multipartUploadTask.onComplete((result: string, context) => {
      console.info(`uploadFile onComplete=${context}`)
      console.info(`uploadFile result=${result}`)
      // 处理完成回调
      console.info(`uploadFile onComplete=${JSON.stringify(context)}`)

      console.info(`uploadFile onCompleteURk=${JSON.stringify(context)}`)

    })

    // 设置错误回调函数
    multipartUploadTask.onError((context) => {


      console.info(`uploadFile onError=${context?.message}`)
      // console.info(`uploadFile onError2=${context.error},${context.result}${context.host}${context.token}`)
      // 处理错误回调
      console.info(`uploadFile onError=${JSON.stringify(context)}`)


    })
    multipartUploadTask.start()
      .then((result) => {
        console.info(`uploadFile start.then=${result}`)
        // 处理任务完成结果
        console.info(`uploadFile start.then=${JSON.stringify(result)}`)
        //无法一次解析完成,需要解析两次(解析取值再解析)
        const resultData: UploadFileBean = JSON.parse(JSON.stringify(result))
        const resultValue = resultData.result
        console.info(`resultValue=${resultValue}`)
        const fileResult: UploadFileResult = JSON.parse(resultValue)
        console.info(`fileResult.key=${fileResult.key}`)

        const fileQNYUrl = QYN_SOURCE_URL + fileResult.key
        console.info(`uploadFile start.then url=${fileQNYUrl}`)
        uploadCallBack.onSuccess(fileQNYUrl)

      })
      .catch((error: Error) => {
        console.info(`uploadFile start.catch=${error}`)
        // 处理任务启动失败错误
        console.info(`uploadFile start.catch=${JSON.stringify(error)}`)

        uploadCallBack.onFail(JSON.stringify(error))

      })

  }

  uploadFileUrl(context: Context, filePath: string, uploadCallBack: UploadCallBack) {
    console.info(`uploadFileUrl filePath= ${filePath}`)
    const uploadConfig: UploadConfig = {
      tokenProvider: () => {
        return new Promise((resolve) => {
          axios.create({}).get<string, AxiosResponse<string>, null>(
            'http://dubbing.csweimei.cn/upload/YuanLiToken')
            .then((response: AxiosResponse<string>) => {
              console.info(JSON.stringify(response.data));
              let bean: QiNiuYunResp = JSON.parse(JSON.stringify(response.data))
              console.info(`uploadFile token：${bean.token}`)
              resolve(String(bean.token))
            })
            .catch((error: AxiosError) => {
              console.info(JSON.stringify(error));
            });

        })
      },
      // apiServerUrl:'wm.csweimei.cn/fileChange/',
      // tokenProvider:()=>Promise.resolve(this.token),
      // key:"",
      // uploadHosts:'wm.csweimei.cn/fileChange/', //服务器 URL，默认为 api.qiniu.com，专有云根据情况填写。不是上传域名公有云不传
      protocol: 'HTTPS', //protocol：HTTP 协议，默认 HTTPS。
      logLevel: 'INFO'//logLevel：日志级别，默认为 NONE，不输出任何日志。
    }
    // 创建上传数据
    // const fileData = UploadFile.fromPath('/data/storage/xxx.pdf')
    const fileData: UploadFile = UploadFile.fromUri(filePath)

    //生成时间戳
    let timestamp = Math.floor(Date.now()/1000)
    let randomNum = Math.floor(Math.random() * 1000) // 生成0-999之间的随机数


    // 从文件路径中提取文件名（含后缀）
    let fileName = filePath.substring(filePath.lastIndexOf('/') + 1);
    // 获取文件后缀（无后缀时返回空字符串）,如 pdf
    let extension = fileName.lastIndexOf('.') >= 0 ? fileName.substring(fileName.lastIndexOf('.') + 1) : '';
    let uploadName = extension ? `${timestamp}_${randomNum}.${extension}` : `${timestamp}_${randomNum}`;
    console.info(`uploadFile 上传文件名：${uploadName}`)


    //存放路径格式为：软件首字母缩写+/+文件路径
    //例：文档转换器 上传格式为：wdzhq/文件路径

    //fileChange/wdzhq/xxxxx.pdf

    const key = 'fileChange/wdzhq/' +  uploadName

    console.info(`uploadFile 上传文件路径：${key}`)

    fileData.key = key;
    // const fileData: FileData = { type: 'string', data: 'content1111111' }


    // 创建分片上传任务
    const multipartUploadTask = createMultipartUploadV2Task(context, fileData, uploadConfig)
    // const multipartUploadTask = createDirectUploadTask( context, fileData, uploadConfig)
    // 设置进度回调函数
    multipartUploadTask.onProgress((context) => {
      // 处理进度回调
      console.info(`uploadFile onProgress=${JSON.stringify(context)}`)
    })
    // 设置完成回调函数
    multipartUploadTask.onComplete((result: string, context) => {
      console.info(`uploadFile onComplete=${context}`)
      console.info(`uploadFile result=${result}`)
      // 处理完成回调
      console.info(`uploadFile onComplete=${JSON.stringify(context)}`)

      console.info(`uploadFile onCompleteURk=${JSON.stringify(context)}`)

    })

    // 设置错误回调函数
    multipartUploadTask.onError((context) => {


      console.info(`uploadFile onError=${context?.message}`)
      // console.info(`uploadFile onError2=${context.error},${context.result}${context.host}${context.token}`)
      // 处理错误回调
      console.info(`uploadFile onError=${JSON.stringify(context)}`)


    })
    multipartUploadTask.start()
      .then((result) => {
        console.info(`uploadFile start.then=${result}`)
        // 处理任务完成结果
        console.info(`uploadFile start.then=${JSON.stringify(result)}`)
        //无法一次解析完成,需要解析两次(解析取值再解析)
        const resultData: UploadFileBean = JSON.parse(JSON.stringify(result))
        const resultValue = resultData.result
        console.info(`resultValue=${resultValue}`)
        const fileResult: UploadFileResult = JSON.parse(resultValue)
        console.info(`fileResult.key=${fileResult.key}`)

        const fileQNYUrl = QYN_SOURCE_URL + fileResult.key
        console.info(`uploadFile start.then url=${fileQNYUrl}`)
        uploadCallBack.onSuccess(fileQNYUrl)

      })
      .catch((error: Error) => {
        console.info(`uploadFile start.catch=${error}`)
        // 处理任务启动失败错误
        console.info(`uploadFile start.catch=${JSON.stringify(error)}`)

        uploadCallBack.onFail(JSON.stringify(error))

      })


  }

}