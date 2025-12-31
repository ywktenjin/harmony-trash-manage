// 文字识别结果接口
export interface OCRResult{
  log_id: number
  words_result_num: number
  words_result: WordsResultItem[]
}

export interface WordsResultItem {
  words: string
}

export interface AudioIdentifyParams{
  taskID: string,
}
export interface AudioIdentifyResultA{
  Data: object,
  RequestId: string
}

//voiceChangeData
export interface voiceChangeDataParams{
  TaskId: number
  Status: number
  StatusStr: string
  Result: string
  ErrorMsg: string
  ResultDetail: null
}