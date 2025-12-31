/**
 * 图片识别服务API
 */
import HttpUtils from "../utils/HttpUtils";
import { BusinessError } from "@kit.BasicServicesKit"
import { GetPhotoTokenBean,
  BaiDuIdentifyRes,
  BaiDuIdentifyResContent,
  BaiDuIdentifyResContentItem,
  BaiDuIdentifyType,
  BaiDuIdentifyCarParams,
  CarIdentifyResponse,
  CarIdentifyResult} from "../bean/photoIdentifyServiceBean/GetPhotoTokenBean";
import { OCRResult, WordsResultItem } from "../bean/voiceIdentifyServiceBean/VoiceIdentifyBean";

export default class PhotoIdentifyService{

  url: string = ''
  grant_type: string = 'client_credentials'
  client_id: string = 'tdsUw1DKflFd2p6lS3dxQE1i'  // 普通OCR
  client_secret: string = 'Zxe3BvGc6A4oL8adl4uf91FU0ZW8KBMS'  // 普通OCR

  client_id_A: string = '1ttoIPtQRO0HwSUhqFXswCqt'  // 图像OCR
  client_secret_A: string = 'xVXG5WipWYqwlTWUT5x1oJPWCd75AePS'  // 图像OCR

  //格式转换AppCode
  APPCODE: string  = "904ad3374e844f1793c6aff6e2940b0e";   //三个月过期一次
  /**百度获取百度AccessToken*/
  APP_TOKEN = "https://aip.baidubce.com/oauth/2.0/token";
  /**百度识别*/
  GET_TEXT = "https://aip.baidubce.com/rest/2.0/ocr/v1/accurate_basic";
  /**百度组合识别*/
  GET_COMBINATION = "https://aip.baidubce.com/api/v1/solution/direct/imagerecognition/combination";
  /**手写体识别*/
  GET_HANDWRITING = "http://token.csweimei.cn/orc/GetOCRSign";


  /**
   * 通过API Key和Secret Key获取的access_token(普通OCR)
   */
  IDCordIdentify(): Promise<string>{

    this.url = `${this.APP_TOKEN}?grant_type=${this.grant_type}&client_id=${this.client_id}&client_secret=${this.client_secret}`

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: GetPhotoTokenBean = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        console.info('access_token:' + responseData.access_token)

        if(responseData.access_token){
          resolve(responseData.access_token)
        }else {
          reject('错误')
        }

      }).catch((err: BusinessError) => {
        console.info('res1111122222' + err.message)
      })
    })
  }

  /**
   * 百度识别IMG
   */
  BaiDuIdentify(access_token: string, image: string): Promise<WordsResultItem[]>{
    console.info('access_token:' + access_token)
    console.info('image:' + image)
    this.url = `${this.GET_TEXT}?access_token=${access_token}`

    const baseImage = encodeURIComponent(image)

    let identifyParams='image='+baseImage

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('POST')
      HttpUtils.setHead2()
      HttpUtils.setExtraData(identifyParams)
      HttpUtils.request().then((response) => {
        console.info('BaiDuIdentify返回值:' + response)
        console.info('BaiDuIdentify返回值:' + response.result)
        let responseData: OCRResult = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        let responseResult: WordsResultItem[] = JSON.parse(`${JSON.stringify(responseData.words_result)}`)
        console.info('responseResult:' + responseResult)
        console.info('responseResult:' + JSON.stringify(responseResult))

        if(responseResult){
          resolve(responseResult)
        }else {
        }

      }).catch((err: BusinessError) => {
        console.info('res11111' + err.message)
      })
    })
  }

  /**
   * 通过API Key和Secret Key获取的access_token(图像OCR)
   */
  IDCordIdentifyA(): Promise<string>{

    this.url = `${this.APP_TOKEN}?grant_type=${this.grant_type}&client_id=${this.client_id_A}&client_secret=${this.client_secret_A}`

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('GET')
      HttpUtils.request().then((response) => {
        //转换为需要的类型,主要是便于提取其中的token值为字符串类型
        console.info('返回值:' + response.result)
        let responseData: GetPhotoTokenBean = JSON.parse(`${response.result}`)
        console.info('responseData:' + responseData)
        console.info('access_token:' + responseData.access_token)

        if(responseData.access_token){
          resolve(responseData.access_token)
        }else {
          reject('错误')
        }

      }).catch((err: BusinessError) => {
        console.info('res1111122222' + err.message)
      })
    })
  }

  /**
   * 百度识别IMG(图像识别)
   */
  BaiDuIdentifyA(access_token: string, image: string, BaiduImgType: string[]): Promise<BaiDuIdentifyResContentItem[]>{
    console.info('access_token:' + access_token)
    console.info('image:' + image)
    console.info('BaiduImgType:' + BaiduImgType)
    this.url = `${this.GET_COMBINATION}?access_token=${access_token}`

    // 去掉 base64 数据前缀，获取纯 base64 编码
    let base64Data = image
    if (image.startsWith('data:image/')) {
      base64Data = image.split(',')[1]
    }

    const body = JSON.stringify({ image: base64Data, scenes: BaiduImgType})

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('POST')
      HttpUtils.setHead4()
      HttpUtils.setExtraData(body)
      HttpUtils.request().then((response) => {
        console.info('BaiDuIdentify图像识别返回值:' + response)
        console.info('BaiDuIdentify图像识别返回值:' + response.result)
        
        // 解析响应数据
        let responseData: BaiDuIdentifyRes<BaiDuIdentifyType> = JSON.parse(`${response.result}`)
        console.info('responseData图像识别:' + JSON.stringify(responseData))
        
        // 合并所有类型的识别结果
        let allResults: BaiDuIdentifyResContentItem[] = []
        
        // 遍历传入的类型数组，从result中提取对应的识别结果
        for (let i = 0; i < BaiduImgType.length; i++) {
          let type = BaiduImgType[i]
          
          // 特殊处理地标识别
          if (type === 'landmark') {
            console.info('开始处理地标识别，响应数据:' + JSON.stringify(responseData.result.landmark))
            let landmarkContent = responseData.result.landmark
            if (landmarkContent) {
              console.info('landmarkContent存在:' + JSON.stringify(landmarkContent))
              if (landmarkContent.result) {
                console.info('landmarkContent.result存在:' + JSON.stringify(landmarkContent.result))
                // 地标识别的结果是字符串，需要转换为标准格式
                let landmarkName = landmarkContent.result.landmark
                console.info('地标名称:' + landmarkName + ', 类型:' + typeof landmarkName)
                if (landmarkName && typeof landmarkName === 'string' && landmarkName.trim() !== '') {
                  allResults.push({
                    name: landmarkName,
                    score: '1.0' // 地标识别没有score，设置为1.0
                  } as BaiDuIdentifyResContentItem)
                  console.info(`✅ landmark类型识别成功: ${landmarkName}`)
                } else {
                  console.warn('⚠️ landmark类型识别结果为空或无效，landmarkName=' + landmarkName)
                }
              } else {
                console.warn('⚠️ landmarkContent.result不存在')
              }
            } else {
              console.warn('⚠️ landmark类型在响应中不存在')
            }
            continue
          }
          
          // 处理其他类型的识别结果
          let typeContent: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem> | undefined
          
          // 根据类型名称获取对应的识别结果
          switch (type) {
            case 'animal':
              typeContent = responseData.result.animal
              break
            case 'plant':
              typeContent = responseData.result.plant
              break
            case 'dishs':
              typeContent = responseData.result.dishs
              break
            case 'ingredient':
              typeContent = responseData.result.ingredient
              break
            case 'currency':
              typeContent = responseData.result.currency
              break
          }
          
          if (typeContent && typeContent.result && Array.isArray(typeContent.result)) {
            // 将当前类型的结果添加到总结果中
            allResults = allResults.concat(typeContent.result)
            console.info(`${type}类型识别结果:` + JSON.stringify(typeContent.result))
          }
        }
        
        console.info('responseResult图像识别(合并后):' + JSON.stringify(allResults))

        if(allResults && allResults.length > 0){
          resolve(allResults)
        }else {
          reject('未找到识别结果')
        }

      }).catch((err: BusinessError) => {
        console.info('res11111' + err.message)
        reject(err.message)
      })
    })
  }

  /**
   * 车辆识别
   */
  CarBaiDuIdentify(access_token: string, image: string): Promise<CarIdentifyResponse>{
    console.info('access_token:' + access_token)
    console.info('image:' + image)
    this.url = `https://aip.baidubce.com/rest/2.0/image-classify/v1/car?access_token=${access_token}`

    // 去掉 base64 数据前缀，获取纯 base64 编码
    let base64Data = image
    if (image.startsWith('data:image/')) {
      base64Data = image.split(',')[1]
    }
    
    // 百度API要求使用 application/x-www-form-urlencoded 格式，参数需要URL编码
    const baseImage = encodeURIComponent(base64Data)
    let identifyParams = 'image=' + baseImage

    return new Promise((resolve, reject) => {
      HttpUtils.setUrl(this.url)
      HttpUtils.setMethod('POST')
      HttpUtils.setHead2() // 设置为 application/x-www-form-urlencoded
      HttpUtils.setExtraData(identifyParams) // 传递URL编码的字符串，而不是对象
      HttpUtils.request().then((response) => {
        console.info('CarBaiDuIdentify返回值:' + response)
        console.info('CarBaiDuIdentify返回值:' + response.result)
        
        let responseData: CarIdentifyResponse = JSON.parse(`${response.result}`)
        console.info('responseData:' + JSON.stringify(responseData))
        
        // 检查是否有错误
        if (responseData.error_code) {
          console.error('车辆识别错误:' + responseData.error_msg)
          reject(responseData.error_msg || '识别失败')
          return
        }

        if(responseData && responseData.result){
          resolve(responseData)
        }else {
          reject('未找到识别结果')
        }

      }).catch((err: BusinessError) => {
        console.info('CarBaiDuIdentify请求错误:' + err.message)
        reject(err.message)
      })
    })
  }

}