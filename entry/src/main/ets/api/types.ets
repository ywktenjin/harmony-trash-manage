// API 响应基础类型
export interface BaseResult<T> {
  code: number;
  message: string;
  data: T;
}

// 关联实体类型
export interface CorrelationEntity {
  // 有的接口返回 id 为 number，有的为 string，这里统一兼容
  id: string | number;
  // 部分接口（例如搜索联想词）返回的是 name 字段
  name?: string;
  // 部分商品/垃圾实体使用 productname 作为名称字段
  productclode?: string;
  productname?: string;
  price?: string;
  price1?: string;
  salescount?: string;
  type?: string;
  img?: string;
  recommend?: string;
  stock?: string;
  describe?: string;
  status?: string;
  addtime?: string;
  spec?: SpecEntity[];
}

// 规格实体类型
export interface SpecEntity {
  id: string;
  price: string;
  oldprice?: string;
  spec: string;
  color?: string;
  img?: string;
}

// 测试题选项
export interface TestQuestionOption {
  id: string | number;
  questionid: string | number;
  answers: string;
}

// 测试题实体
export interface TestQuestionEntity {
  id: string | number;
  code?: string;
  questions: string;
  answer: string;
  score?: string;
  level?: string;
  list: Array<TestQuestionOption>;
}

// 测试题结果项
export interface TestResultItem {
  userid: string;
  questionid: string;
  myanswer: string;
  trueanswer: string;
  istrue: string;
  score: string;
  level: string;
}

// 状态实体（接口返回）
export interface StateEntity {
  code?: number;
  message?: string;
  data?: Record<string, string | number | boolean>;
}

// 答案列表实体
export interface AnswerListEntity {
  id?: string | number;
  userid?: string;
  questionid?: string;
  myanswer?: string;
  trueanswer?: string;
  istrue?: string;
  score?: string;
  level?: string;
  addtime?: string;
}

// 进度项接口
export interface ProgressItem {
  key: string | number;
  value: string | boolean;
}

// 进度数据接口
export interface ProgressData {
  index: number;
  score: number;
  answers: Array<ProgressItem>;
  results: Array<ProgressItem>;
  correctAnswers: Array<ProgressItem>;
}

// 地址实体
export interface AddressEntity {
  id?: string | number;
  userid?: string;
  name?: string;          // 收货人姓名
  phone?: string;         // 联系电话
  province?: string;      // 省份
  city?: string;          // 城市
  address?: string;       // 详细地址
  isDefault?: string | number | boolean;  // 是否默认地址
  addtime?: string;       // 添加时间
  // 后端返回的字段名（兼容）
  receiver?: string;      // 收货人姓名（后端字段名）
  tel?: string;           // 联系电话（后端字段名）
  area?: string;          // 地区（后端字段名，可能包含省市区）
  detailaddr?: string;    // 详细地址（后端字段名）
  isdefault?: string | number | boolean;  // 是否默认地址（后端字段名）
}

// 地址列表实体（接口返回的数据部分，为地址数组）
export type AddressListEntity = Array<AddressEntity>;

// 删除地址请求参数
export interface DeleteAddrParams {
  id: string | number;
}

// 设置默认地址请求参数
export interface SetDefaultAddrParams {
  id: string | number;
}

// 新增地址请求参数（前端字段）
export interface AddAddrParams {
  userid: string;
  name: string;
  phone: string;
  province: string;
  city: string;
  address: string;
}

// 编辑地址请求参数（前端字段）
export interface EditAddrParams {
  id: string | number;
  userid: string;
  name: string;
  phone: string;
  province: string;
  city: string;
  address: string;
}

// 后端接口期望的字段格式
interface BackendAddrParams {
  userid: string;
  receiver?: string;  // 收货人姓名
  tel?: string;       // 联系电话
  area?: string;      // 地区（省+市）
  detailaddr?: string; // 详细地址
}

// 新增地址后端请求参数
export interface BackendAddAddrParams extends BackendAddrParams {
}

// 编辑地址后端请求参数
export interface BackendEditAddrParams extends BackendAddrParams {
  id: string | number;
}

