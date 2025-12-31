
import { AppStorageV2,  } from '@kit.ArkUI';
import { GetQuestionByCity, AddResult, GetResultByUserID } from '../../api/rubbishApi';
import { TestQuestionEntity, TestQuestionOption, TestResultItem, AnswerListEntity, ProgressData, ProgressItem } from '../../api/types';
import { USER_INFO_STORAGE_KEY, TEST_QUESTION_LIST_KEY, TEST_PROGRESS_KEY, LEVEL_COMPLETED_STATUS_KEY, LEVEL_RESULT_LIST_KEY } from '../../common/StorageKeys';
import { UserInfoType } from '../../bean/TypeBean';
import promptAction from '@ohos.promptAction';

@Builder
export function AnswerTestBuilder(){
  AnswerTest()// 修正1：标签调用组件
}

@Component
export struct AnswerTest { // 修正2：移除多余括号
  // 修正3：路由栈初始化为null，不手动new
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!
  // 优化：设默认标题（或保留空值，跳转时传参）
  name: string = '答题测试';
  // 当前选中的关卡
  @State currentLevel: number = 1;
  // 题目列表
  @State questionList: Array<TestQuestionEntity> = [];
  // 当前题目索引（从0开始）
  @State currentQuestionIndex: number = 0;
  // 用户答案记录（key: 题目id, value: 选项值A/B/C/D）
  @State userAnswers: Map<string | number, string> = new Map();
  // 加载状态
  @State isLoading: boolean = false;
  // 当前关卡的成绩
  @State currentScore: number = 0;
  // 答题结果记录（key: 题目id, value: true/false表示是否正确）
  @State answerResults: Map<string | number, boolean> = new Map();
  // 正确答案记录（key: 题目id, value: 正确答案）
  @State correctAnswers: Map<string | number, string> = new Map();
  // 是否显示结果页面
  @State showResultPage: boolean = false;
  // 结果列表
  @State resultList: Array<AnswerListEntity> = [];
  // 是否正在加载结果
  @State isLoadingResult: boolean = false;
  // 关卡完成状态（key: 关卡号, value: 是否已及格）
  @State levelPassed: Map<number, boolean> = new Map();
  // 关卡完成记录（key: 关卡号, value: 是否已答完并出结果）
  @State levelCompleted: Map<number, boolean> = new Map();
  // 关卡得分记录（key: 关卡号, value: 得分）
  @State levelScores: Map<number, number> = new Map();
  // 关卡结果缓存（key: 关卡号, value: 结果列表）
  @State levelResultCache: Map<number, Array<AnswerListEntity>> = new Map();
  // 上次访问的关卡
  @State lastVisitedLevel: number = 1;
  // 是否已初始化（避免重复加载）
  private isInitialized: boolean = false;

  /**
   * 获取用户ID
   */
  getUserId(): string {
    const stored = AppStorage.get<UserInfoType>(USER_INFO_STORAGE_KEY);
    let id: string | number | undefined = stored?.user_id ?? stored?.uid;
    if (id === undefined || id === null) {
      console.warn('[AnswerTest] user_id 未找到，默认返回空字符串');
      return '';
    }
    if (typeof id === 'string') {
      return id;
    }
    return `${id}`;
  }

  /**
   * 获取存储键
   */
  getStorageKey(level: number): string {
    return `level${level}`;
  }

  /**
   * 检查关卡是否解锁
   */
  isLevelUnlocked(level: number): boolean {
    if (level === 1) {
      return true; // 第一关总是解锁
    } else if (level === 2) {
      return this.levelPassed.get(1) || false; // 需要第一关及格
    } else if (level === 3) {
      return this.levelPassed.get(2) || false; // 需要第二关及格
    }
    return false;
  }

  /**
   * 获取关卡图标
   */
  getLevelIcon(level: number): Resource {
    const isPassed = this.levelPassed.get(level) || false;
    const isCurrent = this.currentLevel === level;
    
    if (level === 1) {
      // 第一关：及格显示complete2，当前显示time2，否则显示lock
      if (isPassed) {
        return $r('app.media.complete2');
      } else if (isCurrent) {
        return $r('app.media.time2');
      } else {
        return $r('app.media.lock');
      }
    } else if (level === 2) {
      // 第二关：需要第一关及格才能开始
      const level1Passed = this.levelPassed.get(1) || false;
      if (isPassed) {
        return $r('app.media.complete2');
      } else if (level1Passed && isCurrent) {
        return $r('app.media.time2');
      } else {
        return $r('app.media.lock');
      }
    } else if (level === 3) {
      // 第三关：需要第二关及格才能开始
      const level2Passed = this.levelPassed.get(2) || false;
      if (isPassed) {
        return $r('app.media.complete2');
      } else if (level2Passed && isCurrent) {
        return $r('app.media.time2');
      } else {
        return $r('app.media.lock');
      }
    }
    return $r('app.media.lock');
  }

  /**
   * 加载关卡完成状态
   */
  loadLevelPassedStatus() {
    const stored = AppStorage.get<Record<string, boolean>>('LEVEL_PASSED_STATUS') || {};
    this.levelPassed.clear();
    Object.keys(stored).forEach((key: string) => {
      const level = parseInt(key);
      if (!isNaN(level)) {
        this.levelPassed.set(level, stored[key]);
      }
    });
  }

  /**
   * 保存关卡完成状态
   */
  saveLevelPassedStatus() {
    const stored: Record<string, boolean> = {};
    this.levelPassed.forEach((value: boolean, key: number) => {
      stored[key.toString()] = value;
    });
    AppStorage.setOrCreate('LEVEL_PASSED_STATUS', stored);
  }

  /**
   * 加载关卡完成记录
   */
  loadLevelCompletedStatus() {
    const stored = AppStorage.get<Record<string, boolean>>(LEVEL_COMPLETED_STATUS_KEY) || {};
    this.levelCompleted.clear();
    Object.keys(stored).forEach((key: string) => {
      const level = parseInt(key);
      if (!isNaN(level)) {
        this.levelCompleted.set(level, stored[key]);
      }
    });
  }

  /**
   * 保存关卡完成记录
   */
  saveLevelCompletedStatus() {
    const stored: Record<string, boolean> = {};
    this.levelCompleted.forEach((value: boolean, key: number) => {
      stored[key.toString()] = value;
    });
    AppStorage.setOrCreate(LEVEL_COMPLETED_STATUS_KEY, stored);
  }

  /**
   * 加载关卡得分记录
   */
  loadLevelScores() {
    const stored = AppStorage.get<Record<string, number>>('LEVEL_SCORES') || {};
    this.levelScores.clear();
    Object.keys(stored).forEach((key: string) => {
      const level = parseInt(key);
      if (!isNaN(level)) {
        this.levelScores.set(level, stored[key]);
      }
    });
  }

  /**
   * 保存关卡得分记录
   */
  saveLevelScores() {
    const stored: Record<string, number> = {};
    this.levelScores.forEach((value: number, key: number) => {
      stored[key.toString()] = value;
    });
    AppStorage.setOrCreate('LEVEL_SCORES', stored);
  }

  /**
   * 加载关卡结果缓存
   */
  loadLevelResultCache() {
    const stored = AppStorage.get<Record<string, Array<AnswerListEntity>>>(LEVEL_RESULT_LIST_KEY) || {};
    this.levelResultCache.clear();
    Object.keys(stored).forEach((key: string) => {
      const level = parseInt(key);
      if (!isNaN(level)) {
        this.levelResultCache.set(level, stored[key]);
      }
    });
  }

  /**
   * 保存关卡结果缓存
   */
  saveLevelResultCache() {
    const stored: Record<string, Array<AnswerListEntity>> = {};
    this.levelResultCache.forEach((value: Array<AnswerListEntity>, key: number) => {
      stored[key.toString()] = value;
    });
    AppStorage.setOrCreate(LEVEL_RESULT_LIST_KEY, stored);
  }

  /**
   * 根据本地数据构建结果列表（用于缓存/离线显示）
   */
  buildLocalResultList(userId: string): Array<AnswerListEntity> {
    const list: Array<AnswerListEntity> = [];
    this.questionList.forEach((question: TestQuestionEntity) => {
      list.push({
        userid: userId,
        questionid: question.id?.toString() || '',
        myanswer: this.userAnswers.get(question.id) || '',
        trueanswer: this.correctAnswers.get(question.id) || question.answer || ''
      });
    });
    return list;
  }

  /**
   * 根据本地数据构建结果列表（包含得分信息，用于提交后立即显示）
   */
  buildLocalResultListWithScore(userId: string): Array<AnswerListEntity> {
    const list: Array<AnswerListEntity> = [];
    this.questionList.forEach((question: TestQuestionEntity) => {
      const isCorrect = this.answerResults.get(question.id) || false;
      const score = isCorrect ? '10' : '0';
      list.push({
        userid: userId,
        questionid: question.id?.toString() || '',
        myanswer: this.userAnswers.get(question.id) || '',
        trueanswer: this.correctAnswers.get(question.id) || question.answer || '',
        score: score
      });
    });
    return list;
  }

  /**
   * 保存上次访问的关卡
   */
  saveLastVisitedLevel() {
    AppStorage.setOrCreate('LAST_VISITED_LEVEL', this.currentLevel);
  }

  /**
   * 加载上次访问的关卡
   */
  loadLastVisitedLevel(): number {
    return AppStorage.get<number>('LAST_VISITED_LEVEL') || 1;
  }

  /**
   * 恢复结果页面数据（仅恢复结果页面相关数据，不重复加载状态）
   */
  async restoreResultPageData() {
    // 确保显示结果页面
    this.showResultPage = true;
    this.isLoadingResult = true;
    
    // 清空答题过程中的临时状态，避免界面混乱
    this.userAnswers.clear();
    this.answerResults.clear();
    this.correctAnswers.clear();
    this.currentQuestionIndex = 0;
    
    // 优先使用已保存的得分（避免重复计算）
    const savedScore = this.levelScores.get(this.currentLevel) || 0;
    this.currentScore = savedScore;
    
    // 从存储中恢复题目信息，便于显示题干
    const storedQuestions = this.getStoredQuestionList(this.currentLevel);
    if (storedQuestions && storedQuestions.length > 0) {
      this.questionList = storedQuestions;
    } else {
      // 如果本地没有题目，尝试从接口获取（仅用于显示题干）
      try {
        const userId = this.getUserId();
        const response = await GetQuestionByCity(userId);
        if (response.code === 200 && response.data && response.data.length > 0) {
          this.questionList = response.data;
          this.saveQuestionList(this.currentLevel, response.data);
        }
      } catch (error) {
        console.error('恢复题目列表异常:', error);
      }
    }
    
    // 先尝试使用缓存的结果列表
    const cachedResult = this.levelResultCache.get(this.currentLevel);
    if (cachedResult && cachedResult.length > 0) {
      // 按照题目列表的顺序重新排序结果列表
      this.resultList = this.sortResultListByQuestionOrder(cachedResult);
      this.isLoadingResult = false;
      
      // 如果得分未保存或为0，从缓存结果计算得分（仅计算一次）
      if (this.currentScore === 0) {
        let totalScore = 0;
        cachedResult.forEach((item: AnswerListEntity) => {
          if (item.score) {
            const scoreValue = typeof item.score === 'string' ? parseInt(item.score) : (item.score as number);
            totalScore += scoreValue || 0;
          }
        });
        if (totalScore > 0) {
          this.currentScore = totalScore;
          this.levelScores.set(this.currentLevel, totalScore);
          this.saveLevelScores();
        }
      }
    }
    
    // 尝试从接口获取最新结果（可选，不影响显示）
    try {
      const userId = this.getUserId();
      const getResponse = await GetResultByUserID(userId, this.currentLevel);
      if (getResponse.code === 200 && getResponse.data && getResponse.data.length > 0) {
        // 按照题目列表的顺序重新排序结果列表
        const sortedResultList = this.sortResultListByQuestionOrder(getResponse.data);
        this.resultList = sortedResultList;
        // 更新缓存
        this.levelResultCache.set(this.currentLevel, sortedResultList);
        this.saveLevelResultCache();
        
        // 如果接口返回了得分信息，且当前得分为0，才更新得分（避免重复计算）
        if (this.currentScore === 0) {
          let totalScore = 0;
          getResponse.data.forEach((item: AnswerListEntity) => {
            if (item.score) {
              const scoreValue = typeof item.score === 'string' ? parseInt(item.score) : (item.score as number);
              totalScore += scoreValue || 0;
            }
          });
          if (totalScore > 0) {
            this.currentScore = totalScore;
            this.levelScores.set(this.currentLevel, totalScore);
            this.saveLevelScores();
          }
        }
      }
    } catch (error) {
      console.error('获取结果列表异常:', error);
    } finally {
      this.isLoadingResult = false;
    }
  }

  /**
   * 恢复页面状态（首次加载时调用）
   */
  async restorePageState() {
    // 加载关卡完成状态和得分记录
    this.loadLevelCompletedStatus();
    this.loadLevelPassedStatus();
    this.loadLevelScores();
    this.loadLevelResultCache();
    
    // 恢复上次访问的关卡
    this.lastVisitedLevel = this.loadLastVisitedLevel();
    this.currentLevel = this.lastVisitedLevel;
    
    // 检查当前关卡是否已完成（已出结果）
    const isCompleted = this.levelCompleted.get(this.currentLevel) || false;
    
    if (isCompleted) {
      // 如果已完成，恢复结果页面
      await this.restoreResultPageData();
    } else {
      // 如果未完成，加载题目和进度
      this.showResultPage = false;
      this.resultList = [];
      this.currentScore = 0;
      this.userAnswers.clear();
      this.answerResults.clear();
      this.correctAnswers.clear();
      this.loadQuestions();
    }
  }

  /**
   * 保存题目列表到本地存储
   */
  saveQuestionList(level: number, questions: Array<TestQuestionEntity>) {
    const stored = AppStorage.get<Record<string, Array<TestQuestionEntity>>>(TEST_QUESTION_LIST_KEY) || {};
    stored[this.getStorageKey(level)] = questions;
    AppStorage.setOrCreate(TEST_QUESTION_LIST_KEY, stored);
    console.log(`[保存题目] 关卡${level}的题目已保存，共${questions.length}题`);
  }

  /**
   * 从本地存储获取题目列表
   */
  getStoredQuestionList(level: number): Array<TestQuestionEntity> | null {
    const stored = AppStorage.get<Record<string, Array<TestQuestionEntity>>>(TEST_QUESTION_LIST_KEY);
    if (stored && stored[this.getStorageKey(level)]) {
      return stored[this.getStorageKey(level)];
    }
    return null;
  }

  /**
   * 保存进度到本地存储
   */
  saveProgress(level: number) {
    const answers: Array<ProgressItem> = [];
    this.userAnswers.forEach((value: string, key: string | number) => {
      answers.push({ key: key, value: value });
    });
    
    const results: Array<ProgressItem> = [];
    this.answerResults.forEach((value: boolean, key: string | number) => {
      results.push({ key: key, value: value });
    });
    
    const correctAnswers: Array<ProgressItem> = [];
    this.correctAnswers.forEach((value: string, key: string | number) => {
      correctAnswers.push({ key: key, value: value });
    });
    
    const progress: ProgressData = {
      index: this.currentQuestionIndex,
      score: this.currentScore,
      answers: answers,
      results: results,
      correctAnswers: correctAnswers
    };
    
    const stored = AppStorage.get<Record<string, ProgressData>>(TEST_PROGRESS_KEY) || {};
    stored[this.getStorageKey(level)] = progress;
    AppStorage.setOrCreate(TEST_PROGRESS_KEY, stored);
    console.log(`[保存进度] 关卡${level}的进度已保存，当前题目索引: ${this.currentQuestionIndex}, 得分: ${this.currentScore}`);
  }

  /**
   * 从本地存储恢复进度
   */
  restoreProgress(level: number) {
    const stored = AppStorage.get<Record<string, ProgressData>>(TEST_PROGRESS_KEY);
    if (stored && stored[this.getStorageKey(level)]) {
      const progress = stored[this.getStorageKey(level)];
      this.currentQuestionIndex = progress.index || 0;
      this.currentScore = progress.score || 0;
      
      // 恢复用户答案
      this.userAnswers.clear();
      if (progress.answers && Array.isArray(progress.answers)) {
        progress.answers.forEach((item: ProgressItem) => {
          this.userAnswers.set(item.key, item.value as string);
        });
      }
      
      // 恢复答题结果
      this.answerResults.clear();
      if (progress.results && Array.isArray(progress.results)) {
        progress.results.forEach((item: ProgressItem) => {
          this.answerResults.set(item.key, item.value as boolean);
        });
      }
      
      // 恢复正确答案
      this.correctAnswers.clear();
      if (progress.correctAnswers && Array.isArray(progress.correctAnswers)) {
        progress.correctAnswers.forEach((item: ProgressItem) => {
          this.correctAnswers.set(item.key, item.value as string);
        });
      }
      
      console.log(`[恢复进度] 关卡${level}的进度已恢复，当前题目索引: ${this.currentQuestionIndex}, 得分: ${this.currentScore}`);
      return true;
    }
    return false;
  }

  /**
   * 加载题目（优先从本地存储获取，没有才调用接口）
   */
  async loadQuestions() {
    this.isLoading = true;
    try {
      // 先检查本地存储是否有题目
      const storedQuestions = this.getStoredQuestionList(this.currentLevel);
      if (storedQuestions && storedQuestions.length > 0) {
        console.log(`[加载题目] 从本地存储加载关卡${this.currentLevel}的题目`);
        this.questionList = storedQuestions;
        // 恢复进度
        this.restoreProgress(this.currentLevel);
      } else {
        // 本地没有，调用接口获取
        console.log(`[加载题目] 从接口获取关卡${this.currentLevel}的题目`);
        const userId = this.getUserId();
        const response = await GetQuestionByCity(userId);
        if (response.code === 200 && response.data && response.data.length > 0) {
          this.questionList = response.data;
          // 保存题目列表到本地存储
          this.saveQuestionList(this.currentLevel, response.data);
          // 重置进度
          this.currentQuestionIndex = 0;
          this.userAnswers.clear();
          this.currentScore = 0;
          this.answerResults.clear();
          this.correctAnswers.clear();
          this.saveProgress(this.currentLevel);
        } else {
          console.error('加载题目失败:', response.message);
        }
      }
    } catch (error) {
      console.error('加载题目异常:', error);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 获取当前题目
   */
  getCurrentQuestion(): TestQuestionEntity | null {
    if (this.questionList.length === 0 || this.currentQuestionIndex >= this.questionList.length) {
      return null;
    }
    return this.questionList[this.currentQuestionIndex];
  }

  /**
   * 获取选项标签（A/B/C/D）
   */
  getOptionLabel(index: number): string {
    return String.fromCharCode(65 + index); // A=65, B=66, C=67, D=68
  }

  /**
   * 处理选项点击
   */
  onOptionClick(optionLabel: string, questionId: string | number) {
    // 获取当前题目
    const currentQuestion = this.getCurrentQuestion();
    if (!currentQuestion) {
      return;
    }

    // 保存用户答案
    this.userAnswers.set(questionId, optionLabel);
    
    // 对比正确答案（answer字段可能是A/B/C/D，也可能是选项文本，需要根据实际情况调整）
    const correctAnswer = currentQuestion.answer?.trim().toUpperCase();
    const userAnswer = optionLabel.trim().toUpperCase();
    
    // 判断是否正确（支持直接对比A/B/C/D，也支持对比选项文本）
    let isCorrect = false;
    if (correctAnswer === userAnswer) {
      // 直接匹配A/B/C/D
      isCorrect = true;
    } else {
      // 如果answer是选项文本，需要找到对应的选项索引
      const optionIndex = currentQuestion.list.findIndex(opt => 
        opt.answers?.trim() === correctAnswer || 
        opt.id?.toString() === correctAnswer
      );
      if (optionIndex >= 0) {
        const correctLabel = this.getOptionLabel(optionIndex);
        isCorrect = correctLabel === userAnswer;
      }
    }
    
    // 保存答题结果
    this.answerResults.set(questionId, isCorrect);
    
    // 保存正确答案（用于提交接口）
    this.correctAnswers.set(questionId, correctAnswer);
    
    // 如果答案正确，加10分
    if (isCorrect) {
      this.currentScore += 10;
      console.log(`题目 ${questionId} 回答正确，当前得分: ${this.currentScore}`);
    } else {
      console.log(`题目 ${questionId} 回答错误，正确答案: ${correctAnswer}, 用户答案: ${userAnswer}`);
    }
    
    // 保存进度
    this.saveProgress(this.currentLevel);
    
    // 切换到下一题
    if (this.currentQuestionIndex < this.questionList.length - 1) {
      this.currentQuestionIndex++;
      // 切换题目后再次保存进度
      this.saveProgress(this.currentLevel);
    } else {
      // 题目答完，提交结果
      this.submitResults();
    }
  }

  /**
   * 提交答题结果并获取结果列表
   */
  async submitResults() {
    console.log('所有题目已完成');
    console.log('最终得分:', this.currentScore);
    
    const userId = this.getUserId();
    const level = this.currentScore >= 80 ? '及格' : '不及格';
    
    // 构建提交数据列表
    const resultList: Array<TestResultItem> = [];
    
    this.questionList.forEach((question) => {
      const questionId = question.id.toString();
      const userAnswer = this.userAnswers.get(question.id) || '';
      const correctAnswer = this.correctAnswers.get(question.id) || question.answer || '';
      const isCorrect = this.answerResults.get(question.id) || false;
      const score = isCorrect ? '10' : '0';
      
      resultList.push({
        userid: userId,
        questionid: questionId,
        myanswer: userAnswer,
        trueanswer: correctAnswer,
        istrue: isCorrect ? 'true' : 'false',
        score: score,
        level: level
      });
    });
    
    console.log('提交答题结果:', JSON.stringify(resultList, null, 2));

    // 不论成绩如何，先标记当前关卡已完成并记录得分（确保状态已保存）
    this.levelCompleted.set(this.currentLevel, true);
    this.saveLevelCompletedStatus();
    this.levelScores.set(this.currentLevel, this.currentScore);
    this.saveLevelScores();
    
    // 构建本地结果列表，便于立即展示和缓存（包含得分信息）
    const localResultList = this.buildLocalResultListWithScore(userId);
    this.resultList = localResultList;
    this.levelResultCache.set(this.currentLevel, localResultList);
    this.saveLevelResultCache();
    this.showResultPage = true;

    this.isLoadingResult = true;
    try {
      // 如果及格，立即标记当前关卡为已及格并保存得分，确保图标立即更新
      if (this.isPassed()) {
        this.levelPassed.set(this.currentLevel, true);
        this.levelScores.set(this.currentLevel, this.currentScore);
        this.saveLevelPassedStatus();
        this.saveLevelScores();
      }
      
      // 先提交结果
      const addResponse = await AddResult(resultList);
      if (addResponse.code === 200) {
        console.log('答题结果提交成功');
        // 提交成功后保存最终进度
        this.saveProgress(this.currentLevel);
        
        // 获取结果列表
        const getResponse = await GetResultByUserID(userId, this.currentLevel);
        if (getResponse.code === 200 && getResponse.data && getResponse.data.length > 0) {
          // 按照题目列表的顺序重新排序结果列表
          const sortedResultList = this.sortResultListByQuestionOrder(getResponse.data);
          this.resultList = sortedResultList;
          this.levelResultCache.set(this.currentLevel, sortedResultList);
          this.saveLevelResultCache();
          
          // 从接口返回的结果列表中计算得分（如果接口返回了得分信息）
          let totalScore = 0;
          getResponse.data.forEach((item: AnswerListEntity) => {
            if (item.score) {
              const scoreValue = typeof item.score === 'string' ? parseInt(item.score) : (item.score as number);
              totalScore += scoreValue || 0;
            }
          });
          // 如果接口返回了得分且与当前得分不一致，更新得分
          if (totalScore > 0 && totalScore !== this.currentScore) {
            this.currentScore = totalScore;
            this.levelScores.set(this.currentLevel, totalScore);
            this.saveLevelScores();
          }
          
          // 显示结果页面
          this.showResultPage = true;
        } else {
          console.error('获取结果列表失败:', getResponse.message);
          // 即使获取失败，也显示结果页面（使用本地数据）
          this.showResultPage = true;
        }
      } else {
        console.error('答题结果提交失败:', addResponse.message);
        // 提交失败也显示结果页面（使用本地数据）
        this.showResultPage = true;
      }
    } catch (error) {
      console.error('提交答题结果异常:', error);
      // 异常时也显示结果页面（使用本地数据）
      this.showResultPage = true;
    } finally {
      this.isLoadingResult = false;
    }
  }

  /**
   * 获取题目文本（根据questionid从题目列表中查找）
   */
  getQuestionText(questionId: string): string {
    const question = this.questionList.find(q => q.id.toString() === questionId);
    return question?.questions || '';
  }

  /**
   * 按照题目列表的顺序重新排序结果列表，确保题目显示顺序正确
   * 不额外引入其他题目，同时保证每道题都会在结果中展示
   */
  sortResultListByQuestionOrder(resultList: Array<AnswerListEntity>): Array<AnswerListEntity> {
    if (this.questionList.length === 0) {
      return [];
    }
    
    const sortedList: Array<AnswerListEntity> = [];
    const resultMap = new Map<string, AnswerListEntity>();
    const userId = this.getUserId();
    
    // 将结果列表转换为Map，以questionid为key
    resultList.forEach((item: AnswerListEntity) => {
      const questionId = item.questionid || '';
      if (questionId) {
        resultMap.set(questionId, item);
      }
    });
    
    // 按照题目列表的顺序，从Map中取出对应的结果；若缺失则用题目信息补齐
    this.questionList.forEach((question: TestQuestionEntity) => {
      const questionId = question.id?.toString() || '';
      if (!questionId) {
        return;
      }
      const result = resultMap.get(questionId);
      if (result) {
        sortedList.push(result);
      } else {
        const isCorrect = this.answerResults.get(question.id) || false;
        sortedList.push({
          userid: userId,
          questionid: questionId,
          myanswer: this.userAnswers.get(question.id) || '',
          trueanswer: this.correctAnswers.get(question.id) || question.answer || '',
          istrue: isCorrect ? 'true' : 'false',
          score: isCorrect ? '10' : '0',
          level: question.level || `${this.currentLevel}`
        });
      }
    });
    
    return sortedList;
  }

  /**
   * 判断是否及格
   */
  isPassed(): boolean {
    return this.currentScore >= 80;
  }

  /**
   * 再测一次
   */
  testAgain() {
    // 清除当前关卡进度，重新开始
    const stored = AppStorage.get<Record<string, ProgressData>>(TEST_PROGRESS_KEY) || {};
    const key = this.getStorageKey(this.currentLevel);
    const newStored: Record<string, ProgressData> = {};
    Object.keys(stored).forEach((k: string) => {
      if (k !== key) {
        newStored[k] = stored[k];
      }
    });
    AppStorage.setOrCreate(TEST_PROGRESS_KEY, newStored);
    
    // 重置状态
    this.showResultPage = false;
    this.currentQuestionIndex = 0;
    this.userAnswers.clear();
    this.currentScore = 0;
    this.answerResults.clear();
    this.correctAnswers.clear();
    this.resultList = [];
    this.levelCompleted.set(this.currentLevel, false);
    this.levelPassed.set(this.currentLevel, false);
    this.levelResultCache.delete(this.currentLevel);
    this.saveLevelCompletedStatus();
    this.saveLevelPassedStatus();
    this.saveLevelResultCache();
    
    // 重新加载题目（会从本地存储获取）
    this.loadQuestions();
  }

  /**
   * 下一关
   */
  nextLevel() {
    // 切换到下一关
    if (this.currentLevel < 3) {
      this.showResultPage = false;
      this.onLevelChange(this.currentLevel + 1);
    } else {
      // 已经是最后一关，可以提示或返回首页
      console.log('已经是最后一关');
    }
  }

  /**
   * 关卡切换时加载题目或显示结果
   */
  async onLevelChange(level: number) {
    // 先保存当前关卡进度（只有在未完成且正在答题时才保存）
    const currentIsCompleted = this.levelCompleted.get(this.currentLevel) || false;
    if (this.questionList.length > 0 && !currentIsCompleted && !this.showResultPage) {
      this.saveProgress(this.currentLevel);
    }
    
    // 保存上次访问的关卡
    this.saveLastVisitedLevel();
    
    this.currentLevel = level;
    
    // 检查关卡是否已完成（已出结果）
    const isCompleted = this.levelCompleted.get(level) || false;
    
    if (isCompleted) {
      // 如果已完成，直接显示结果页面，不加载题目
      this.showResultPage = true;
      this.isLoadingResult = true;
      
      // 清空答题过程中的临时状态
      this.userAnswers.clear();
      this.answerResults.clear();
      this.correctAnswers.clear();
      this.currentQuestionIndex = 0;
      
      // 恢复该关卡之前的得分
      const savedScore = this.levelScores.get(level) || 0;
      this.currentScore = savedScore;
      
      // 从存储中恢复题目信息，便于显示题干
      const storedQuestions = this.getStoredQuestionList(level);
      if (storedQuestions && storedQuestions.length > 0) {
        this.questionList = storedQuestions;
      } else {
        // 如果本地没有题目，尝试从接口获取（仅用于显示题干）
        try {
          const userId = this.getUserId();
          const response = await GetQuestionByCity(userId);
          if (response.code === 200 && response.data && response.data.length > 0) {
            this.questionList = response.data;
            this.saveQuestionList(level, response.data);
          }
        } catch (error) {
          console.error('恢复题目列表异常:', error);
        }
      }
      
      // 先尝试使用缓存的结果列表
      const cachedResult = this.levelResultCache.get(level);
      if (cachedResult && cachedResult.length > 0) {
        this.resultList = cachedResult;
        this.isLoadingResult = false;
        // 从缓存结果计算得分（如果得分未保存）
        if (this.currentScore === 0) {
          let totalScore = 0;
          cachedResult.forEach((item: AnswerListEntity) => {
            if (item.score) {
              const scoreValue = typeof item.score === 'string' ? parseInt(item.score) : (item.score as number);
              totalScore += scoreValue || 0;
            }
          });
          if (totalScore > 0) {
            this.currentScore = totalScore;
            this.levelScores.set(level, totalScore);
            this.saveLevelScores();
          }
        }
        
        // 按照题目列表的顺序重新排序结果列表
        this.resultList = this.sortResultListByQuestionOrder(cachedResult);
      }
      
      try {
        // 加载该关卡的结果列表
        const userId = this.getUserId();
        const getResponse = await GetResultByUserID(userId, level);
        if (getResponse.code === 200 && getResponse.data && getResponse.data.length > 0) {
          // 按照题目列表的顺序重新排序结果列表
          const sortedResultList = this.sortResultListByQuestionOrder(getResponse.data);
          this.resultList = sortedResultList;
          this.levelResultCache.set(level, sortedResultList);
          this.saveLevelResultCache();
          // 如果接口返回了结果，从结果列表中计算得分（优先使用接口数据）
          let totalScore = 0;
          getResponse.data.forEach((item: AnswerListEntity) => {
            if (item.score) {
              const scoreValue = typeof item.score === 'string' ? parseInt(item.score) : (item.score as number);
              totalScore += scoreValue || 0;
            }
          });
          // 如果计算出的得分大于0，使用接口返回的得分；否则使用本地保存的得分
          if (totalScore > 0) {
            this.currentScore = totalScore;
            // 更新保存的得分
            this.levelScores.set(level, totalScore);
            this.saveLevelScores();
          } else if (this.currentScore === 0) {
            // 如果接口没有返回得分，使用本地保存的得分
            const savedScore = this.levelScores.get(level) || 0;
            if (savedScore > 0) {
              this.currentScore = savedScore;
            }
          }
        } else {
          console.error('获取结果列表失败:', getResponse.message);
          // 如果接口失败且没有缓存，保持加载状态
          if (!cachedResult || cachedResult.length === 0) {
            this.isLoadingResult = false;
          }
        }
      } catch (error) {
        console.error('获取结果列表异常:', error);
        // 如果接口异常且没有缓存，保持加载状态
        if (!cachedResult || cachedResult.length === 0) {
          this.isLoadingResult = false;
        }
      } finally {
        this.isLoadingResult = false;
      }
    } else {
      // 如果未完成，加载题目和进度
      this.showResultPage = false;
      this.resultList = [];
      this.currentScore = 0;
      this.userAnswers.clear();
      this.answerResults.clear();
      this.correctAnswers.clear();
      this.loadQuestions();
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.back'))
            .margin({left:20})
            .width(25)
            .onClick(() => {
              this.pathStack.pop()
            })
          Text('垃圾测试分类')
            .fontColor('#2B2B2B')
            .margin({ left: 50 })
            .fontSize(22)
            .fontWeight(500)
            .layoutWeight(1)
        }
        .backgroundColor('#FFFFFF')
        .height(50)
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        // 三阶段进度条
        Row() {
          // 第一关
          Row() {
            Text('第一关')
              .fontColor(this.currentLevel === 1 ? '#FFFFFF' : '#666666')
              .fontSize(17)
              .fontWeight(500)
            Image(this.getLevelIcon(1))
              .width(20)
              .height(20)
              .fillColor(this.currentLevel === 1 ? '#FFFFFF' : '#666666')
          }
          .backgroundColor(this.currentLevel === 1 ? '#8CC0FD' : '#FFFFFF')
          .padding({ left: 16, right: 16, top: 17, bottom: 17 })
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            // 第一关总是可以进入
            this.onLevelChange(1);
          })

          // 第二关
          Row() {
            Text('第二关')
              .fontColor(this.currentLevel === 2 ? '#FFFFFF' : '#666666')
              .fontSize(17)
              .fontWeight(500)
            Image(this.getLevelIcon(2))
              .width(20)
              .height(20)
              .fillColor(this.currentLevel === 2 ? '#FFFFFF' : '#666666')
          }
          .backgroundColor(this.currentLevel === 2 ? '#8CC0FD' : '#FFFFFF')
          .padding({ left: 16, right: 16, top: 17, bottom: 17 })
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            // 检查是否可以进入第二关
            if (this.isLevelUnlocked(2) || this.currentLevel === 2) {
              this.onLevelChange(2);
            } else {
              // 显示未解锁提示
              promptAction.showToast({
                message: '未解锁的题目无法查看哦',
                duration: 2000
              });
            }
          })

          // 第三关
          Row() {
            Text('第三关')
              .fontColor(this.currentLevel === 3 ? '#FFFFFF' : '#CCCCCC')
              .fontSize(17)
              .fontWeight(500)
            Image(this.getLevelIcon(3))
              .width(20)
              .height(20)
              .fillColor(this.currentLevel === 3 ? '#FFFFFF' : '#CCCCCC')
          }
          .backgroundColor(this.currentLevel === 3 ? '#8CC0FD' : '#FFFFFF')
          .padding({ left: 16, right: 16, top: 17, bottom: 17 })
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            // 检查是否可以进入第三关
            if (this.isLevelUnlocked(3) || this.currentLevel === 3) {
              this.onLevelChange(3);
            } else {
              // 显示未解锁提示
              promptAction.showToast({
                message: '未解锁的题目无法查看哦',
                duration: 2000
              });
            }
          })
        }
        .width('100%')
        .border({ width: { bottom: 1 ,top:1 }, color: '#E4E4E4' })
        .justifyContent(FlexAlign.SpaceBetween)

        // 题目内容区域或结果页面
        if (this.showResultPage) {
          // 结果页面
          this.buildResultPage()
        } else if (this.isLoading) {
          Column() {
            Text('加载中...')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ top: 50, bottom: 50 })
          }
          .width('100%')
        } else if (this.getCurrentQuestion()) {
          Column() {
            // 题目计数器
            Row() {
              Text(`${this.currentQuestionIndex + 1}`)
                .fontSize(26)
                .fontWeight(600)
                .fontColor('#2B2B2B')
              Text(`/${this.questionList.length}`)
                .fontSize(25)
                .fontWeight(600)
                .fontColor('#CCCCCC')
            }
            .margin({ left: 20, top: 30, bottom: 30 })
            .width('100%')

            // 题目内容
            Text(this.getCurrentQuestion()?.questions || '')
              .fontSize(20)
              .fontColor('#2B2B2B')
              .margin({ left: 20, right: 20, bottom: 50 })
              .width('100%')

            // 选项列表
            Column() {
              if (this.getCurrentQuestion()?.list) {
                ForEach(this.getCurrentQuestion()!.list, (option: TestQuestionOption, index: number) => {
                  Text(option.answers)
                    .fontSize(16)
                    .fontColor('#2B2B2B')
                    .width('100%')
                    .padding({ left: 20, right: 20, top: 15, bottom: 15 })
                    .backgroundColor('#FFFFFF')
                    .border({ width: { left: 1, right: 1 }, color: '#E4E4E4' })
                    .margin({ left: 20, right: 20, bottom: 4 })
                    .onClick(() => {
                      if (this.getCurrentQuestion()) {
                        this.onOptionClick(this.getOptionLabel(index), this.getCurrentQuestion()!.id);
                      }
                    })
                }, (option: TestQuestionOption) => `${option.id}`)
              }
            }
            .width('100%')
            .margin({ bottom: 30 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
      }
    }
    .padding({top:30})
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#E4E4E4' })

    .hideBackButton(true) // 隐藏系统默认返回按钮
    .onReady((ctx: NavDestinationContext) => {
      this.pathStack = ctx.pathStack;
    })
    .onAppear(() => {
      // 页面显示时恢复上次的状态（避免重复初始化）
      if (!this.isInitialized) {
        this.isInitialized = true;
        // 首次加载时，恢复页面状态
        this.restorePageState();
      } else {
        // 已经初始化过，只检查并恢复必要的数据
        // 先加载状态数据（但不重复调用restorePageState）
        this.loadLevelCompletedStatus();
        this.loadLevelPassedStatus();
        this.loadLevelScores();
        this.loadLevelResultCache();
        
        // 恢复上次访问的关卡
        const lastLevel = this.loadLastVisitedLevel();
        if (lastLevel !== this.currentLevel) {
          this.currentLevel = lastLevel;
        }
        
        // 检查当前关卡是否已完成（已出结果）
        const isCompleted = this.levelCompleted.get(this.currentLevel) || false;
        
        if (isCompleted) {
          // 如果已完成，必须显示结果页面
          if (!this.showResultPage) {
            // 如果当前不是结果页面，恢复结果页面状态
            this.restoreResultPageData();
          } else {
            // 如果已经是结果页面，确保数据完整
            if (this.resultList.length === 0 || this.currentScore === 0) {
              // 如果结果列表为空或得分为0，重新加载
              this.restoreResultPageData();
            }
          }
        } else {
          // 如果未完成，显示答题页面
          if (this.showResultPage) {
            this.showResultPage = false;
            this.resultList = [];
            this.currentScore = 0;
          }
          // 如果题目列表为空，加载题目
          if (this.questionList.length === 0) {
            this.loadQuestions();
          }
        }
      }
    })
    .onVisibleAreaChange([0.0, 1.0], (isExpanding: boolean, currentRatio: number) => {
      console.info('TabContent1 isExpanding:' + isExpanding + ', currentRatio:' + currentRatio)

      if (isExpanding && currentRatio >= 0) {
        const isCompleted = this.levelCompleted.get(this.currentLevel) || false;
        if (!isCompleted && !this.showResultPage && this.questionList.length === 0) {
          this.loadQuestions();
        }
      }
    })
    .onDisAppear(() => {
      // 页面消失时保存当前进度和状态
      if (this.questionList.length > 0 && !this.showResultPage) {
        // 只有在答题过程中才保存进度，结果页面不需要保存进度
        this.saveProgress(this.currentLevel);
      }
      // 保存关卡完成状态和得分（确保结果页面的状态被保存）
      if (this.showResultPage) {
        // 标记当前关卡为已完成
        this.levelCompleted.set(this.currentLevel, true);
        this.saveLevelCompletedStatus();
        // 保存得分
        if (this.currentScore > 0) {
          this.levelScores.set(this.currentLevel, this.currentScore);
          this.saveLevelScores();
        }
        // 保存结果列表
        if (this.resultList.length > 0) {
          this.levelResultCache.set(this.currentLevel, this.resultList);
          this.saveLevelResultCache();
        }
        // 保存题目列表（用于结果页面显示题干）
        if (this.questionList.length > 0) {
          this.saveQuestionList(this.currentLevel, this.questionList);
        }
      }
      // 保存当前访问的关卡
      this.saveLastVisitedLevel();
    })
  }


  /**
   * 构建结果页面
   */
  @Builder
  buildResultPage() {
    Column() {
      if (this.isLoadingResult) {
        Column() {
          Text('加载中...')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 50, bottom: 50 })
        }
        .width('100%')
      } else {
        Column() {
          // 得分显示区域
          Row() {
            Text('你的测试得分是')
              .fontSize(17)
              .fontColor('#2B2B2B')
              .margin({ bottom: 10 })

            Text(`${this.currentScore}分`)
              .fontSize(32)
              .fontWeight(500)
              .fontColor('#4A90E2')
              .margin({ bottom: 20, left: 10 })
          }.margin({left:-160})
          Row() {
            if (this.isPassed()) {
              Text('恭喜合格!!!')
                .fontSize(18)
                .fontColor('#4A90E2')
                .fontWeight(500)
            } else {
              Text('很遗憾，80分才能进入下一关哦！')
                .fontSize(18)
                .fontColor('#4A90E2')
                .fontWeight(500)
            }

          }
          .width('100%')
          .margin({ bottom: 30 ,left:35})


          // 结果表格
          Column() {
            // 表头
            Row() {
              Text('题目')
                .fontSize(16)
                .fontColor('#2B2B2B')
                .layoutWeight(2)
              Text('我的答案')
                .fontSize(16)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
              Text('正确答案')
                .fontSize(16)
                .fontColor('#2B2B2B')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
            .width('90%')
            .padding({ left: 5, right: 5, top: 15, bottom: 15 })
            .backgroundColor('#EBF2FA')
            .border({ width: { bottom: 1 }, color: '#FFFFFF' })

            // 表格内容（可滚动，固定高度显示约6道题）
            Scroll() {
              Column() {
                if (this.resultList.length > 0) {
                  ForEach(this.resultList, (item: AnswerListEntity, index: number) => {
                    Row() {
                      Text(this.getQuestionText(item.questionid || ''))
                        .fontSize(14)
                        .fontColor('#2B2B2B')
                        .layoutWeight(2)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      
                  Text(item.myanswer || '')
                    .fontSize(14)
                    .fontColor('#2B2B2B')
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                  
                  Text(item.trueanswer || '')
                    .fontSize(14)
                    .fontColor('#2B2B2B')
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                    }
                    .width('100%')
                    .padding({ left: 5, right: 5, top: 15, bottom: 15 })
                    .border({ width: { bottom: 1 }, color: '#FFFFFF' })
                  }, (item: AnswerListEntity, index: number) => `${item.questionid || item.id || index}`)
                } else {
                  // 如果没有结果列表，使用本地数据构建
                  ForEach(this.questionList, (question: TestQuestionEntity, index: number) => {
                    Row() {
                      Text(question.questions || '')
                        .fontSize(14)
                        .fontColor('#2B2B2B')
                        .layoutWeight(2)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      
                      Text(this.userAnswers.get(question.id) || '')
                        .fontSize(14)
                        .fontColor('#2B2B2B')
                        .layoutWeight(1)
                        .textAlign(TextAlign.Center)
                      
                      Text(this.correctAnswers.get(question.id) || question.answer || '')
                        .fontSize(14)
                        .fontColor('#2B2B2B')
                        .layoutWeight(1)
                        .textAlign(TextAlign.Center)
                    }
                    .width('100%')
                    .padding({ left: 5, right: 5, top: 15, bottom: 15 })
                    .border({ width: { bottom: 1 }, color: '#FFFFFF' })
                  }, (question: TestQuestionEntity) => `${question.id}`)
                }
              }
              .width('100%')
            }
            .width('90%')
            .height(360) // 固定高度，约显示6道题（每道题约60px高度）
            .scrollBar(BarState.Auto)
            .scrollable(ScrollDirection.Vertical)
          }
          .width('90%')
          .margin({ left: 20, right: 20, bottom: 20 })
          .backgroundColor('#EBF2FA')
          .border({ width: 1, color: '#FFFFFF' })

          // 底部操作区域
          Row() {
            // 再测一次
            Column() {
              Image($r('app.media.refresh'))
                .width(45)
                .height(45)
                .fillColor('#FF6B9D')
              Text('再测一次')
                .fontSize(16)
                .fontColor('#FF6B9D')
                .margin({ top: 8 })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.testAgain();
            })

            // 下一关
            Column() {
              Image(this.isPassed() ? $r('app.media.next_pass') : $r('app.media.get_into'))
                .width(45)
                .height(45)
                .fillColor(this.isPassed() ? '#FF9500' : '#CCCCCC')
              Text('下一关')
                .fontSize(16)
                .fontColor(this.isPassed() ? '#FF9500' : '#CCCCCC')
                .margin({ top: 8 })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              if (this.isPassed()) {
                this.nextLevel();
              }
            })
          }
          .width('100%')
          .padding({ left: 5, right: 5, top: 30, bottom: 30 })
          .justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

}