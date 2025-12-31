import HttpUtils from "../utils/HttpUtils"
import { BusinessError } from "@kit.BasicServicesKit"
import { FileChangeBean, FileChangeToken, GetFileBean, GetFileResult, GetPhotoResult } from "../bean/fileChangeServiceBean/FileChangeBean"
import http from '@ohos.net.http';

export interface photoUrlsParams{
  url: string[],
  type: string
}

export interface PhotosChangeToOffice{
  url: string,
  type: string
}

export interface AudioChangeParams{
  base64: string,
  EngineModelType: string
}

/**
 * 文件转换服务API
 * 如PDF转Word等API
 */
export default class FileChangeService{

  url: string = ''

  APP_DOMAIN: string = "https://api.github.com";
  //格式转换AppCode
  APPCODE: string  = "904ad3374e844f1793c6aff6e2940b0e";   //三个月过期一次

  FORMAT_PDF_TO_OFFICE: string  = "http://pdf2doc.ali.duhuitech.com/v1/convert";            //阿里云-pdf转office
  FORMAT_OFFICE_TO_PDF: string  = "https://ali.duhuitech.com/v1/convert";                   //阿里云-office转pdf
  FORMAT_PIC_TO_PDF: string  = "http://ali.duhuitech.com/v1/convert";                       //阿里云-多张图片转pdf
  FORMAT_QUERY: string  = "https://api.duhuitech.com/q";                                    //阿里云-格式转换查询
  USER_MAIN: string  = "http://user.dreamyin.cn/";



  /**
   * 如PDF转Word的API
   */
  uploadToken(url: string, type: string): Promise<string>{

    this.url = `https://pdf2doc.market.alicloudapi.com/v1/convert?url=${url}&type=${type}`

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.setHead(`${this.APPCODE}`)
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: FileChangeBean<FileChangeToken> = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        console.info('url:' + this.url)
        console.info('token:' + responseData.result.token)

        if(responseData.result.token){
          resolve(responseData.result.token)
        }else {
          reject('错误')
        }

      }).catch((err: BusinessError) => {
        console.info('res' + err.message)
      })
    })
  }

  /**
   * 如Word转PDF的API
   */
  upLoadToPDF(url: string, type: string): Promise<string>{

    this.url = `https://doc2pdf.market.alicloudapi.com/v1/convert?url=${url}&type=${type}`

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.setHead(`${this.APPCODE}`)
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: FileChangeBean<FileChangeToken> = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        console.info('url:' + this.url)
        console.info('token:' + responseData.result.token)

        if(responseData.result.token){
          resolve(responseData.result.token)
        }else {
          reject('错误')
        }

      }).catch((err: BusinessError) => {
        console.info('res' + err.message)
      })
    })
  }

  /**
   * 如图片转Office的API
   */
  photosChangeToOffice(url:  string, type:  string): Promise<string>{

    this.url = `https://img2doc.market.alicloudapi.com/v1/convert?url=${url}&type=${type}`

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.setHead(`${this.APPCODE}`)
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: FileChangeBean<FileChangeToken> = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        console.info('url:' + this.url)
        console.info('token:' + responseData.result.token)

        if(responseData.result.token){
          resolve(responseData.result.token)
        }else {
          reject('错误')
        }

      }).catch((err: BusinessError) => {
        console.info('res' + err.message)
      })
    })
  }

  /**
   * 如PDF转Word的API
   * 获取文件
   */
  getFile(token: string): Promise<GetFileResult> {
    console.info('token11111:' + token)
    this.url = `https://api.duhuitech.com/q?token=${token}`

    //使用异步循环代替递归调用
    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: GetFileBean<GetFileResult> = JSON.parse(`${response.result}`)

        console.info('返回值(result):' + responseData.result)

        if(responseData.result){
          console.info('转换后的文件地址: ' + responseData.result)
          resolve(responseData.result)
        }else {
          reject('转换失败')
        }

      }).catch((err: BusinessError) => {
        console.info('res>>>>>>>>>>>' + err.message)
      })
    })
  }

  /**
   * 如多张图片转PDF的API
   */
  photosChange(urls: string[], type:  string): Promise<string>{
    console.info('urls:' + urls)
    console.info('type:' + type)
    // 图片转PDF使用不同的API端点
    // 如果type是'img'，使用图片转PDF的API；否则使用文档转PDF的API
    if (type === 'img') {
      this.url = this.FORMAT_PIC_TO_PDF  // 'http://ali.duhuitech.com/v1/convert'
    } else {
      this.url = 'https://doc2pdf.market.alicloudapi.com/v1/convert'
    }

    let photoUrlsParams: photoUrlsParams = {
      url: urls,
      type: type
    }

    //使用异步循环代替递归调用
    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('POST')
      HttpUtils.setHead1(`${this.APPCODE}`)
      HttpUtils.setExtraData(photoUrlsParams)
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: FileChangeBean<FileChangeToken> = JSON.parse(`${response.result}`)

        console.info('返回值(token):' + responseData.result.token)

        if(responseData.result.token){
          console.info('转换后的文件地址token: ' + responseData.result.token)
          resolve(responseData.result.token)
        }else {
          reject('转换失败')
        }

      }).catch((err: BusinessError) => {
        console.error('photosChange请求失败: ' + err.message)
        reject('请求失败: ' + err.message)
      })
    })
  }


  /**
   * 如多张图片转PDF的API,OFFICE转PDF的API
   * 获取图片转PDF的地址
   */
  getPhotoPdf(token: string): Promise<GetPhotoResult> {
    this.url = `https://api.duhuitech.com/q?token=${token}`

    //使用异步循环代替递归调用
    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        try {
          let responseData: GetFileBean<GetPhotoResult> = JSON.parse(`${response.result}`)

          console.info('返回值(result):' + JSON.stringify(responseData.result))

          if(responseData.result){
            // 返回完整的GetPhotoResult对象，包含status等信息
            console.info('转换状态: ' + responseData.result.status)
            console.info('转换后的文件地址: ' + responseData.result.pdfurl)
            resolve(responseData.result)
          }else {
            // 如果result不存在，创建一个默认的失败状态对象
            reject('转换失败：未返回结果')
          }
        } catch (parseError) {
          console.error('解析响应数据失败: ' + parseError)
          reject('解析响应数据失败: ' + (parseError instanceof Error ? parseError.message : String(parseError)))
        }

      }).catch((err: BusinessError) => {
        console.error('请求失败: ' + err.message)
        reject('请求失败: ' + err.message)
      })
    })

  }

  /**
   * 音频转文字API
   */
  audioChange(base64: string, EngineModelType: string): Promise<string>{
    console.info('base64:' + base64)
    console.info('EngineModelType:' + EngineModelType)
    this.url = 'http://token.csweimei.cn/pcsoundtotext/Index'

    const body = JSON.stringify({ base64: base64, EngineModelType: EngineModelType})

    //使用异步循环代替递归调用
    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('POST')
      HttpUtils.setHead3('application/json')
      HttpUtils.setExtraData(body)
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('VoiceChange返回值:' + response.result)
        let responseData = response.result as string
        if(responseData){
          console.info('')
          resolve(responseData)
        }else {
          reject('转换失败')
        }

      }).catch((err: BusinessError) => {
        console.info('res>>>>>>>>>>>' + err.message)
      })
    })
  }

}