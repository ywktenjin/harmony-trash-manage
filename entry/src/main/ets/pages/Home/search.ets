
import { AppStorageV2 } from '@kit.ArkUI';

import { SEARCH_KEYWORDS_KEY, SEARCH_HISTORY_KEY } from '../../common/StorageKeys';
import { GetRubbishByKeywords } from '../../api/rubbishApi';
import { BaseResult, CorrelationEntity } from '../../api/types';

interface CategoryDetailConfig {
  icon: Resource;
  categoryLabel: string;
  subtitle: string;
  accentColor: string;
  guidanceTitle: string;
  guidelines: Array<string>;
}


@Builder
export function searchBuilder(){
  search()// 修正1：标签调用组件
}

@Component
export struct search { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '搜索';
  @State searchText: string = '';
  @State searchResults: Array<CorrelationEntity> = [];
  @State searchSuggestions: Array<CorrelationEntity> = [];
  @State isLoading: boolean = false;
  @State hasSearched: boolean = false; // 标记是否已经执行过搜索
  @State searchHistory: Array<string> = [];
  @State selectedCategoryId: number | null = null;
  @State selectedItemName: string = '';
  private searchTimer: number | null = null;
  private lastSearchKeyword: string = ''; // 记录上次搜索的关键词
  private currentSearchKeyword: string = ''; // 当前正在搜索的关键词，用于防止竞态条件

  aboutToAppear(): void {
    // 从 AppStorage 获取关键字
    const keywords = AppStorage.get<string>(SEARCH_KEYWORDS_KEY);
    const history = AppStorage.get<Array<string>>(SEARCH_HISTORY_KEY);
    if (history && history.length > 0) {
      this.searchHistory = history.slice(0, 4);
    } else {
      this.searchHistory = [];
    }
    if (keywords && keywords.trim() !== '') {
      this.searchText = keywords;
      AppStorage.setOrCreate(SEARCH_KEYWORDS_KEY, '');
      this.hasSearched = false;
      this.searchResults = [];
      this.searchSuggestions = [];
      this.lastSearchKeyword = '';
      this.currentSearchKeyword = '';
      this.selectedCategoryId = null;
      this.selectedItemName = '';
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.back'))
            .width(24)
            .height(24)
            .onClick(() => this.pathStack.pop())

          Row() {
            TextInput({ placeholder: '请输入物品', text: this.searchText })
              .placeholderColor('#e6e6e6')
              .layoutWeight(1)
              .backgroundColor(Color.Transparent)
              .fontColor('#333333')
              .fontSize(16)
              .onChange(value => {
                this.searchText = value;
                // 清除之前的定时器
                if (this.searchTimer !== null) {
                  clearTimeout(this.searchTimer);
                  this.searchTimer = null;
                }
                // 如果输入框为空，清空所有状态
                if (!value || value.trim() === '') {
                  this.searchSuggestions = [];
                  this.searchResults = [];
                  this.hasSearched = false;
                  this.lastSearchKeyword = '';
                  this.currentSearchKeyword = '';
                  this.selectedCategoryId = null;
                  this.selectedItemName = '';
                  return;
                }
                this.selectedCategoryId = null;
                this.selectedItemName = '';
                // 更新搜索建议（从接口获取）
                this.updateSearchSuggestions(value.trim());
                // 设置防抖，1000ms后自动搜索（延长搜索时间，确保用户输入完整关键词）
                this.searchTimer = setTimeout(() => {
                  const trimmedValue = value.trim();
                  // 只有当输入的关键词与当前搜索结果的关键词不同时，才执行新搜索
                  if (trimmedValue && trimmedValue !== this.lastSearchKeyword) {
                    this.performSearch(trimmedValue);
                  }
                  this.searchTimer = null;
                }, 500);
              })
              .onSubmit(() => {
                // 清除定时器，防止 onChange 的防抖触发重复搜索
                if (this.searchTimer !== null) {
                  clearTimeout(this.searchTimer);
                  this.searchTimer = null;
                }
                // 立即执行搜索
                const trimmedValue = this.searchText.trim();
                if (trimmedValue) {
                  // 立即更新搜索关键词，防止 onChange 的定时器触发重复搜索
                  this.lastSearchKeyword = trimmedValue;
                  this.selectedCategoryId = null;
                  this.selectedItemName = '';
                  this.performSearch(trimmedValue);
                }
              })
            Image($r('app.media.eliminate'))
              .width(20)
              .height(20)
              .onClick(() => {
                // 清除定时器
                if (this.searchTimer !== null) {
                  clearTimeout(this.searchTimer);
                  this.searchTimer = null;
                }
                this.searchText = '';
                this.searchResults = [];
                this.searchSuggestions = [];
                this.hasSearched = false;
                this.lastSearchKeyword = '';
                this.currentSearchKeyword = '';
                this.selectedCategoryId = null;
                this.selectedItemName = '';
              })
          }
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#FFFFFF')
          .border({ width: { bottom: 1 }, color: '#FF1831DD' })
          .alignItems(VerticalAlign.Center)
          .margin({ left: 12, right: 12 })
        }
        .margin({ top: 30 })
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)
        .padding({
          left: 12,
          right: 12,
          top: 8,
          bottom: 8
        })
        .backgroundColor('#FFFFFF')

        if (this.selectedCategoryId !== null) {
          if (this.getCategoryConfig(this.selectedCategoryId) !== null) {
            this.renderCategoryDetail(this.getCategoryConfig(this.selectedCategoryId)!);
          } else {
            this.renderEmptyCategoryInfo();
          }
        } else if (this.searchSuggestions.length > 0) {
          // 显示搜索建议列表（可滚动）
          List() {
            ForEach(this.searchSuggestions, (suggestion: CorrelationEntity, index: number) => {
              ListItem() {
                Column() {
                  Row() {
                    Image($r('app.media.candidate_search'))
                      .width(18)
                      .height(18)
                      .margin({ right: 12 })
                      .opacity(0.6)
                    Text((suggestion.name || suggestion.productname || '').trim())
                      .fontSize(16)
                      .fontColor('#666666')
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 20, right: 20 })
                  .justifyContent(FlexAlign.Start)
                  .onClick(() => this.handleSuggestionClick(suggestion))

                  // 分割线（最后一项不显示）
                  if (index < this.searchSuggestions.length - 1) {
                    Row()
                      .width('100%')
                      .height(1)
                      .backgroundColor('#F0F0F0')
                      .margin({ left: 20 })
                  }
                }
                .width('100%')
                .backgroundColor('#FFFFFF')
              }
            }, (suggestion: CorrelationEntity, index: number) => {
              const keyId = suggestion.id !== null && suggestion.id !== undefined ? String(suggestion.id) : `sg_${index}`;
              return `${keyId}_${index}`;
            })
          }
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFFFFF')
        } else if (this.hasSearched && this.searchResults.length > 0) {
          // 已执行搜索且有结果，显示搜索结果列表（可滚动，样式同搜索建议）
          List() {
            ForEach(this.searchResults, (item: CorrelationEntity, index: number) => {
              ListItem() {
                Column() {
                  Row() {
                    Image($r('app.media.candidate_search'))
                      .width(18)
                      .height(18)
                      .margin({ right: 12 })
                      .opacity(0.6)
                    Text((item.name || item.productname || '').trim())
                      .fontSize(16)
                      .fontColor('#666666')
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 20, right: 20 })
                  .justifyContent(FlexAlign.Start)
                  .onClick(() => this.handleSuggestionClick(item))

                  // 分割线（最后一项不显示）
                  if (index < this.searchResults.length - 1) {
                    Row()
                      .width('100%')
                      .height(1)
                      .backgroundColor('#F0F0F0')
                      .margin({ left: 20 })
                  }
                }
                .width('100%')
                .backgroundColor('#FFFFFF')
              }
            }, (item: CorrelationEntity, index: number) => {
              return `${item.id !== null && item.id !== undefined ? String(item.id) : `item_${index}`}_${index}`;
            })
          }
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFFFFF')
        } else {
          // 默认显示搜索历史
          Column() {
            Row() {
              Text('搜索历史')
                .fontColor('#8a8a8a')
                .fontSize(19)
                .margin({ right: 230 })
              Image($r('app.media.search_delet'))
                .width(20)
                .height(20)
                .onClick(() => this.clearSearchHistory())
            }
            .width('100%')
            .padding({
              left: 25,
              right: 15,
              top: 30,
              bottom: 10
            })

            Row({ space: 12 }) {
              if (this.searchHistory.length > 0) {
                ForEach(this.searchHistory, (item: string, index: number) => {
                  Row() {
                    Text(item)
                      .fontSize(15)
                      .fontColor('#555555')
                      .textAlign(TextAlign.Center)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .padding({
                    left: 16,
                    right: 16
                  })
                  .height(32)
                  .backgroundColor('#F5F6FA')
                  .borderRadius(16)
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => this.handleHistoryClick(item))
                }, (item: string, index: number) => `${item}_${index}`)
              }
            }
            .width('100%')
            .height(44)
            .alignItems(VerticalAlign.Center)
            .padding({ left: 25, right: 25, bottom: 20 })
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#fafafa')
    }
    .hideBackButton(true)
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
  }

  // 更新搜索建议（从接口获取）
  private async updateSearchSuggestions(keyword: string): Promise<void> {
    if (!keyword || keyword.trim() === '') {
      this.searchSuggestions = [];
      return;
    }

    try {
      // 调用接口获取搜索建议（使用搜索框的关键词和 Home 页面的城市）
      const response: BaseResult<Array<CorrelationEntity>> = await GetRubbishByKeywords(keyword);

      console.log('搜索建议接口调用 - keywords:', keyword);
      console.log('搜索建议接口返回数据:', JSON.stringify(response, null, 2));

      // 处理两种响应格式：
      // 1. 标准格式：{ code: 200, message: 'success', data: [...] }
      // 2. 简化格式：{ data: [...] } （没有 code 和 message，只要有 data 就认为成功）
      const isSuccess =
        (response.code === 200 || response.code === 0) || (response.data && Array.isArray(response.data));

      if (isSuccess) {
        const dataList: Array<CorrelationEntity> = response.data || [];
        console.log('搜索建议列表数据:', dataList);
        console.log('搜索建议列表数量:', dataList.length);

        // 从返回的数据中提取名称作为搜索建议：
        // 接口返回字段名为 name（如 "PE塑料"），我们优先使用 name，没有则退回 productname
        const suggestions: Array<CorrelationEntity> = [];
        for (let i = 0; i < dataList.length && suggestions.length < 11; i++) {
          const item: CorrelationEntity = dataList[i];
          const label: string = (item.name || item.productname || '').trim();
          if (label !== '') {
            suggestions.push(item);
            console.log(`建议项 ${suggestions.length}:`, label);
          }
        }

        this.searchSuggestions = suggestions;
        console.log('最终搜索建议列表:', this.searchSuggestions);
      } else {
        console.error('获取搜索建议失败 - code:', response.code, 'message:', response.message || 'undefined');
        this.searchSuggestions = [];
      }
    } catch (error) {
      console.error('获取搜索建议异常:', error);
      this.searchSuggestions = [];
    }
  }

  // 执行搜索
  private async performSearch(keywords: string): Promise<void> {
    if (!keywords || keywords.trim() === '') {
      return;
    }

    const trimmedKeywords = keywords.trim();
    this.selectedCategoryId = null;
    this.selectedItemName = '';

    // 如果关键词与上次相同，不重复搜索
    if (trimmedKeywords === this.lastSearchKeyword && this.hasSearched) {
      console.log('关键词相同，跳过搜索:', trimmedKeywords);
      return;
    }

    // 防止竞态条件：如果当前正在搜索不同的关键词，忽略旧的请求
    this.currentSearchKeyword = trimmedKeywords;
    const searchId = trimmedKeywords; // 用于标识当前搜索请求

    this.isLoading = true;
    this.lastSearchKeyword = trimmedKeywords; // 记录当前搜索的关键词
    // 先不设置 hasSearched，等拿到结果后再设置
    // 先不清空 searchResults，避免闪烁

    try {
      console.log('[搜索开始] keywords:', trimmedKeywords, 'searchId:', searchId);
      const response: BaseResult<Array<CorrelationEntity>> = await GetRubbishByKeywords(trimmedKeywords);

      // 检查是否是当前最新的搜索请求，如果不是，忽略结果
      if (this.currentSearchKeyword !== searchId) {
        console.log('[搜索已过期] 忽略旧的搜索结果，当前关键词:', this.currentSearchKeyword, '搜索关键词:', searchId);
        return;
      }

      console.log('[搜索响应] 响应类型:', typeof response);
      console.log('[搜索响应] 完整响应:', JSON.stringify(response, null, 2));
      console.log('[搜索响应] response.code:', response?.code);
      console.log('[搜索响应] response.message:', response?.message);
      console.log('[搜索响应] response.data:', response?.data);

      // 检查响应格式是否正确
      if (!response || typeof response !== 'object') {
        console.error('[搜索失败] 响应格式错误，response 不是对象:', response);
        if (this.currentSearchKeyword === searchId) {
          this.searchResults = [];
          this.hasSearched = true;
        }
        return;
      }

      // 处理两种响应格式：
      // 1. 标准格式：{ code: 200, message: 'success', data: [...] }
      // 2. 简化格式：{ data: [...] } （没有 code 和 message，只要有 data 就认为成功）
      const isSuccess =
        (response.code === 200 || response.code === 0) || (response.data && Array.isArray(response.data));

      if (isSuccess) {
        const dataList: Array<CorrelationEntity> = response.data || [];
        console.log('[搜索数据] 数据列表:', JSON.stringify(dataList, null, 2));
        console.log('[搜索数据] 列表数量:', dataList.length);

        // 再次检查是否是当前最新的搜索请求
        if (this.currentSearchKeyword !== searchId) {
          console.log('[搜索已过期] 忽略旧的搜索结果（赋值前）');
          return;
        }

        // 打印每个搜索结果的详细信息
        for (let i = 0; i < dataList.length; i++) {
          const item = dataList[i];
          console.log(`[搜索结果 ${i + 1}]`, {
            id: item.id,
            name: item.name,
            productname: item.productname,
            price: item.price,
            price1: item.price1,
            img: item.img,
            describe: item.describe
          });
        }

        // 确保数据正确赋值，触发重新渲染
        this.searchResults = dataList;
        this.hasSearched = true; // 现在才设置为已搜索
        console.log('[状态更新] searchResults.length:', this.searchResults.length);
        console.log('[状态更新] hasSearched:', this.hasSearched);
        console.log('[显示条件] hasSearched && length > 0:', this.hasSearched && this.searchResults.length > 0);

        // 如果有搜索结果，清空建议列表
        if (this.searchResults.length > 0) {
          this.searchSuggestions = [];
        }
      } else {
        // 搜索失败，静默处理，不显示提示
        console.error('[搜索失败] code:', response?.code, 'message:', response?.message);
        console.error('[搜索失败] 完整响应:', JSON.stringify(response, null, 2));
        // 检查是否是当前最新的搜索请求
        if (this.currentSearchKeyword === searchId) {
          this.searchResults = [];
          this.hasSearched = true; // 即使失败也标记为已搜索，避免显示建议列表
        }
      }
    } catch (error) {
      // 搜索失败，静默处理，不显示提示
      console.error('[搜索异常] 错误类型:', typeof error);
      console.error('[搜索异常] 错误信息:', error);
      console.error('[搜索异常] 错误详情:', JSON.stringify(error, Object.getOwnPropertyNames(error), 2));
      // 检查是否是当前最新的搜索请求
      if (this.currentSearchKeyword === searchId) {
        this.searchResults = [];
        this.hasSearched = true; // 即使失败也标记为已搜索，避免显示建议列表
      }
    } finally {
      if (this.currentSearchKeyword === searchId) {
        this.isLoading = false;
      }
    }
  }

  private updateSearchHistory(keyword: string): void {
    const trimmedKeyword: string = keyword.trim();
    if (!trimmedKeyword) {
      return;
    }
    let history: Array<string> = (AppStorage.get<Array<string>>(SEARCH_HISTORY_KEY) || []).slice();
    history = history.filter(item => item !== trimmedKeyword);
    history.unshift(trimmedKeyword);
    if (history.length > 4) {
      history = history.slice(0, 4);
    }
    AppStorage.setOrCreate(SEARCH_HISTORY_KEY, history);
    this.searchHistory = history;
  }

  private clearSearchHistory(): void {
    AppStorage.setOrCreate(SEARCH_HISTORY_KEY, []);
    this.searchHistory = [];
  }

  private handleHistoryClick(keyword: string): void {
    const trimmed: string = keyword.trim();
    if (!trimmed) {
      return;
    }
    this.searchText = trimmed;
    // 历史点击再次提升到最新
    this.updateSearchHistory(trimmed);
    this.selectedCategoryId = null;
    this.selectedItemName = '';
    this.updateSearchSuggestions(trimmed);
    this.performSearch(trimmed);
  }

  private handleSuggestionClick(item: CorrelationEntity): void {
    const label: string = (item.name || item.productname || '').trim();
    if (!label) {
      return;
    }
    this.searchText = label;
    this.updateSearchHistory(label);

    const categoryId: number | null = this.resolveCategoryId(item.id);
    if (categoryId !== null) {
      this.selectedCategoryId = categoryId;
      this.selectedItemName = label;
      this.searchSuggestions = [];
      this.searchResults = [];
      this.hasSearched = false;
    } else {
      // 无匹配分类时回退到普通搜索
      this.selectedCategoryId = null;
      this.selectedItemName = '';
      this.performSearch(label);
    }
  }

  private resolveCategoryId(rawId: string | number | undefined | null): number | null {
    if (rawId === null || rawId === undefined) {
      return null;
    }
    const numericId: number = Number(rawId);
    if (isNaN(numericId)) {
      return null;
    }
    if (numericId === 1 || numericId === 10) {
      return 1;
    }
    if (numericId === 3) {
      return 3;
    }
    if (numericId === 7) {
      return 7;
    }
    if (numericId === 9) {
      return 9;
    }
    return null;
  }

  @Builder
  private renderEmptyCategoryInfo() {
    Column() {
      Text('暂无分类信息')
        .fontColor('#999999')
        .fontSize(16)
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private renderCategoryDetail(config: CategoryDetailConfig) {
    Column() {
      Column() {
        Text(this.selectedItemName || config.categoryLabel)
          .fontSize(24)
          .fontWeight(600)
          .fontColor('#2B2B2B')
          .margin({ top: 12, bottom: 24 })

        Image(config.icon)
          .width(56)
          .height(56)
          .objectFit(ImageFit.Contain)

        Text(config.categoryLabel)
          .fontColor(config.accentColor)
          .fontSize(16)
          .fontWeight(500)
          .margin({ top: 16, bottom: 10 })

        Text(config.subtitle)
          .fontSize(14)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .lineHeight(22)
          .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 20 })

      Row()
        .width('100%')
        .height(1)
        .backgroundColor('#EDEDED')

      Column() {
        Text(config.guidanceTitle)
          .fontSize(18)
          .fontWeight(600)
          .fontColor('#2B2B2B')
          .margin({ top: 24, bottom: 16 })
          .textAlign(TextAlign.Center)

        Column({ space: 10 }) {
          ForEach(config.guidelines, (line: string, index: number) => {
            Text(`${index + 1}.${line}`)
              .fontSize(15)
              .fontColor('#3C3C3C')
              .lineHeight(24)
              .textAlign(TextAlign.Start)
          }, (line: string, index: number) => `${index}_${line}`)
        }
      }
      .width('100%')
    }
    .width('100%')
    .layoutWeight(1)
    .backgroundColor('#FFFFFF')
    .padding({ left: 24, right: 24, top: 12, bottom: 40 })
  }

  private getCategoryConfig(categoryId: number | null): CategoryDetailConfig | null {
    switch (categoryId) {
      case 1:
      case 10:
        return {
          icon: $r('app.media.recoverable'),
          categoryLabel: '可回收物',
          subtitle: '废纸、塑料、玻璃、金属和布料五大类',
          accentColor: '#2D8DFA',
          guidanceTitle: '可回收物投放指导',
          guidelines: [
            '纸类收集请注意不要混入被污染过的纸类物品，避免揉团，应展开压平叠放。',
            '投放的牛奶盒、果汁盒、酸奶盒等饮品包装建议展开后冲洗干净并压扁。',
            '投放瓶罐类物品应尽可能将容器内部产品尽量倒尽，清理干净后投放。',
            '玻璃类物品应小心轻放，以免割伤破损，最好是装袋或用容器装好后投放。',
            '纺织类注意清洁勿沾人脏污物，建议叠放整齐并归类打包。'
          ]
        };
      case 3:
        return {
          icon: $r('app.media.harmful'),
          categoryLabel: '有害垃圾',
          subtitle: '废电池、废日光灯管、过期药品、油漆桶等',
          accentColor: '#E03647',
          guidanceTitle: '有害垃圾投放指导',
          guidelines: [
            '有害垃圾应连带包装或盛装容器一起投放，避免破损泄漏。',
            '废旧灯管、温度计等易碎品应放入原包装或其他保护容器后投放。',
            '废药品连同包装一并密封，避免随意拆散混入其他垃圾。',
            '电池、油漆桶等需防止受潮挤压，保持容器完整密闭。'
          ]
        };
      case 7:
        return {
          icon: $r('app.media.other'),
          categoryLabel: '干垃圾',
          subtitle: '砖瓦陶瓷、渣土、卫生间废纸等难以回收物',
          accentColor: '#CDCD30',
          guidanceTitle: '干垃圾投放指导',
          guidelines: [
            '其他垃圾投放指导禁止混投，应投入干垃圾收集容器。',
            '干垃圾投放前应保持周边环境整洁，必要时做好密封以防渗漏。'
          ]
        };
      case 9:
        return {
          icon: $r('app.media.food_waste'),
          categoryLabel: '厨余垃圾',
          subtitle: '骨头、菜根、菜叶等食品类废物',
          accentColor: '#00B874',
          guidanceTitle: '厨余垃圾投放指导',
          guidelines: [
            '厨余垃圾应从产生时就与其他类别垃圾分开归类，去除食材食品的包装物。',
            '餐厨垃圾中的废弃食用油脂应单独存放并交付专业回收。',
            '难以生物降解的贝壳、大骨头等宜作为其他垃圾投放。',
            '厨余垃圾滤去多余水分后再投放，避免滴漏污染。'
          ]
        };
      default:
        return null;
    }
  }

  // 构建搜索结果项
  @Builder
  buildResultItem(item: CorrelationEntity) {
    Row() {
      // 列表项统一使用 candidate_search 图标
      Row() {
        Image($r('app.media.candidate_search'))
          .width(36)
          .height(36)
          .objectFit(ImageFit.Contain)
      }
      .width(60)
      .height(60)
      .borderRadius(12)
      .margin({ right: 12 })
      .backgroundColor('#EDF1FA')
      .justifyContent(FlexAlign.Center)

      Column() {
        // 名称：优先使用 name，如果没有则使用 productname
        if ((item.name || item.productname || '').trim()) {
          Text((item.name || item.productname || '').trim())
            .fontSize(16)
            .fontColor('#333333')
            .fontWeight(500)
            .margin({ bottom: 8 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }

        // 价格：优先使用 price，如果没有则使用 price1
        if ((item.price || item.price1 || '').trim()) {
          Text(`¥${(item.price || item.price1 || '').trim()}`)
            .fontSize(18)
            .fontColor('#FF1831DD')
            .fontWeight(600)
        }

        // 描述
        if (item.describe && item.describe.trim() !== '') {
          Text(item.describe)
            .fontSize(12)
            .fontColor('#999999')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({
      left: 15,
      right: 15,
      top: 12,
      bottom: 12
    })
    .backgroundColor('#FAFAFA')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }
}