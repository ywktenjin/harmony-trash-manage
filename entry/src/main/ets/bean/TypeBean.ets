export interface  xieyiParmas{
 url:string,
  title:string,
}
export interface loginBean <count> {
 list:count
}
export interface loginBeanParmas  {
 data:UserInfoType
}
// Pdf文件类型重构
export interface PdfFileBean {
  fileName: string
  fileDate: string
  fileSize: string
  duration?: string
}
// 文件信息
export interface FileInfo {
  id: string
  name: string
  content: string
  createTime: string
  updateTime: string
  sandboxPath?: string  // 沙箱文件路径
  scanType?: 'image_recognition' | 'text_identify'  // 扫描类型：图像识别或文本识别
  photoBase64?: string  // 照片base64
  recognitionResult?: string  // 识别结果（JSON字符串）
  imageRecognitionStyle?: ImageTitleBean  // 图像识别样式（仅图像识别需要）
  thumbnailUri?: string  // 缩略图URI，用于列表显示
  deletedTime?: string  // 删除时间（回收站使用）
}
//  获取用户使用信息
export interface GetUserUseInfoParams{
  account: string
  scanSum?:  number
  signin?: number
  identifySum?: number
}
export interface ImageTitleBean {
  id?: number
  icon: ResourceStr
  label: string
  scenes?: string
  explanation?: string
}
// 登录参数
export interface loginParams {
 open_id: string,
 nickname?: string,
 sex?: string,
 headurl?: string,
 appid: string,
}
export interface isUserInfoType{
 userid?: string,
 sign: string
}

export interface UserInfoType {
  user_id?: string
  app_id?: number
  tel?: string
  name?: string
  uid?: string
  pwd?: string
  headimg?: string
  headurl?: string  // 添加headurl字段，用于存储头像URL
  src?: string
  ctime?: string
  lastip?: string
  lastapp?: string
  lasttime?: string
  ukey?: string
  agent?: string
  wx_openid?: string
  open_id?: string  // 添加open_id字段，用于存储QQ/微信登录的open_id
  appid?: string    // 添加appid字段，用于存储应用ID
  deviceid?: string
  mac?: string
  nickname?: string
  sex?: number
  num?: number
}



