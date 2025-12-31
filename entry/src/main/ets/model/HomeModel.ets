import { ImageTitleBean } from "../bean/TypeBean";

// 文件处理区域资源数组
export const fileHandleAreaArray: ImageTitleBean[] = [
  {id: 1, label: '文件排版', icon: $r('app.media.home_file_a'),},
  {id: 2, label: '表格识别', icon: $r('app.media.home_file_c'),},
  {id: 3, label: '拍图识字', icon: $r('app.media.home_file_d'),},
  {id: 4, label: '拍照扫描', icon: $r('app.media.home_file_e'),},
  {id: 5, label: '文字翻译', icon: $r('app.media.home_file_f'),}
]

// 图像识别区域资源数组
export const imageRecognitionAreaArray: ImageTitleBean[] = [
  {id: 1, label: '动物识别', icon: $r('app.media.home_identify_a'),scenes: 'animal'},
  {id: 2, label: '植物识别', icon: $r('app.media.home_identify_b'),scenes: 'plant'},
  {id: 3, label: '地标识别', icon: $r('app.media.home_identify_c'),scenes: 'landmark'},
  {id: 4, label: '菜品识别', icon: $r('app.media.home_identify_d'),scenes: 'dishs'},
  {id: 5, label: '果蔬识别', icon: $r('app.media.home_identify_e'),scenes: 'ingredient'},
  //{id: 6, label: '货币识别', icon: $r('app.media.home_identify_f'),scenes: 'currency'},
  {id: 7, label: '车型识别', icon: $r('app.media.home_identify_g'),scenes: ''}
]
// 格式转换区域资源数组
export const formatConversionAreaArray: ImageTitleBean[] = [
  {id: 1, label: 'pdf转word', icon: $r('app.media.home_format_a'),},
  {id: 2, label: 'pdf转ppt', icon: $r('app.media.home_format_b'),},
  {id: 3, label: 'pdf转excel', icon: $r('app.media.home_format_c'),},
  {id: 4, label: 'pdf转txt', icon: $r('app.media.home_format_f'),},
  {id: 5, label: 'word转pdf', icon: $r('app.media.home_format_g'),},
  {id: 6, label: 'excel转pdf', icon: $r('app.media.home_format_g'),},
  {id: 7, label: 'jpg转pdf', icon: $r('app.media.home_format_g'),},
  {id: 8, label: 'ppt转pdf', icon: $r('app.media.home_format_g'),}
]