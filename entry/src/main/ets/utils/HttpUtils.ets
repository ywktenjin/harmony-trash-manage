import { http } from '@kit.NetworkKit';
import { BusinessError } from "@kit.BasicServicesKit"

// 定义拦截器接口
interface Interceptor {
  onRequest?(options: http.HttpRequestOptions, url: string): RequestResult | void;
  onResponse?(response: http.HttpResponse): http.HttpResponse | void;
}

// 定义请求结果接口
interface RequestResult {
  options: http.HttpRequestOptions;
  url: string;
}

class HttpUtils{
  url: string;
  extraData: Object;
  options: http.HttpRequestOptions;
  token: string;
  interceptors: Interceptor[];

  constructor() {
    this.url = '';
    this.extraData = '';
    this.options = {
      method: http.RequestMethod.GET,
      extraData: this.extraData,
      header: {'Content-Type':'application/json'},
      readTimeout: 50000,
      connectTimeout: 50000,
    };
    this.token = '';
    this.interceptors = [];
  }

  // 添加拦截器
  addInterceptor(interceptor: Interceptor) {
    this.interceptors.push(interceptor);
  }

  // 清空拦截器
  clearInterceptors() {
    this.interceptors = [];
  }

  setUrl(url: string){
    this.url = url;
  }

  setMethod(method: string){
    switch (method){
      case 'GET':
        this.options.method = http.RequestMethod.GET;
        break;
      case 'DELETE':
        this.options.method = http.RequestMethod.DELETE;
        break;
      case 'POST':
        this.options.method = http.RequestMethod.POST;
        break;
      case 'PUT':
        this.options.method = http.RequestMethod.PUT;
        break;
      default :
        this.options.method = http.RequestMethod.GET;
        break;
    }
  }

  setExtraData(extraData: Object){
    this.options.extraData = extraData;
  }

  setOptions(options: http.HttpRequestOptions){
    this.options = options;
  }

  setToken(token: string){
    this.options.header = {'token':token,'Content-Type':'application/json'};
  }

  setHead(head: string){
    this.options.header = {'Content-Type':'application/json', 'Authorization': `APPCODE ${head}`};
    console.info('head:' + JSON.stringify(this.options.header));
  }

  setHead1(head: string){
    this.options.header = {'Content-Type': 'application/json; charset=UTF-8', 'Authorization': `APPCODE ${head}`};
    console.info('head:' + JSON.stringify(this.options.header));
  }

  setHead2(){
    this.options.header = {'Content-Type': 'application/x-www-form-urlencoded'};
    console.info('head:' + JSON.stringify(this.options.header));
  }

  setHead3(head: string){
    this.options.header = {'Content-Type':'application/json', 'Accept': head};
    console.info('head:' + JSON.stringify(this.options.header));
  }

  setHead4(){
    this.options.header = {'Content-Type': 'application/json; charset=UTF-8'};
    console.info('head:' + JSON.stringify(this.options.header));
  }

  resetOptions() {
    this.options = {
      method: http.RequestMethod.GET,
      extraData: this.extraData,
      header: {'Content-Type':'application/json'},
      readTimeout: 50000,
      connectTimeout: 50000,
    };
  }

  request(): Promise<http.HttpResponse>{
    let httpRequest = http.createHttp();
    httpRequest.on('headersReceive',(header) => {
      console.info('header:' + JSON.stringify(header));
    });

    // 应用请求拦截器
    let processedUrl = this.url;
    let processedOptions: http.HttpRequestOptions = JSON.parse(JSON.stringify(this.options));


    console.info('url:' + this.url)
    console.info('options:' + JSON.stringify(this.options))
    console.info('options:' + processedOptions)


    for (const interceptor of this.interceptors) {
      if (interceptor.onRequest) {
        const result = interceptor.onRequest(processedOptions, processedUrl);
        if (result) {
          processedOptions = result.options;
          processedUrl = result.url;
        }
      }
    }

    // 发送请求
    return httpRequest.request(processedUrl, processedOptions).then((response) => {
      // 应用响应拦截器
      let processedResponse = response;

      console.info('response:' + JSON.stringify(response));

      for (const interceptor of this.interceptors) {
        if (interceptor.onResponse) {
          const result = interceptor.onResponse(processedResponse);
          if (result) {
            processedResponse = result;
            console.info('response:' + JSON.stringify(result));
          }
        }
      }
      // 重置选项以避免影响后续请求
      this.resetOptions();

      return processedResponse;
    })
  }
}

export default new HttpUtils();
