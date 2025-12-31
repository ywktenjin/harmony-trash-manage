export interface GetPhotoTokenBean{
  refresh_token: string
  expires_in: number
  session_key: string
  access_token: string
  scope: string
  session_secret: string
}

export interface BaiDuIdentifyRes<T>{
  result: T
  log_id: number
}

// 地标识别的结果结构
export interface LandmarkResult {
  landmark: string
}

// 地标识别的特殊结构
export interface LandmarkIdentifyResContent {
  result: LandmarkResult
  log_id: number
}

export interface BaiDuIdentifyType{
  animal?: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem>
  plant?: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem>
  landmark?: LandmarkIdentifyResContent
  dishs?: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem>
  ingredient?: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem>
  currency?: BaiDuIdentifyResContent<BaiDuIdentifyResContentItem>
}

// 真正内容
export interface BaiDuIdentifyResContent<T>{
  result:  T[]
  log_id: number
}

// 识别结果
export interface BaiDuIdentifyResContentItem{
  score: string | number  // API 可能返回字符串或数字
  name: string
}


//  车辆识别传入参数
export interface BaiDuIdentifyCarParams{
  image: string
}

// 车辆识别返回结果
export interface CarIdentifyResult {
  score: number
  year: string
  name: string
}

// 车辆位置信息
export interface CarLocationResult {
  top: number
  left: number
  width: number
  height: number
}

// 车辆识别完整返回
export interface CarIdentifyResponse {
  result: CarIdentifyResult[]
  color_result?: string
  location_result?: CarLocationResult
  log_id: number
  error_code?: number
  error_msg?: string
}