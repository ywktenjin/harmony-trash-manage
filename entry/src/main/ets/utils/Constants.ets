import { Permissions } from '@kit.AbilityKit';
import { audio } from '@kit.AudioKit';

export class Constants {
  static MIN_DB = -90;
  static LINE_SPACE = 6;
  static LR_PADDING = 16;
  static VOLUME_MAX = 32768
  static TOP_BAR_HEIGHT = 50;
  static DRAW_LINE_WIDTH = 2;
  static CANVAS_ASPECT_RADIO = 8;
  static ANIMATOR_DURATION = 30000;
  static DATA_DIR = '/audio_files';
  static MICROPHONE_PERMISSION: Permissions = 'ohos.permission.MICROPHONE';
  static CHANNEL_NUM = audio.AudioChannel.CHANNEL_1;
  static SAMPLING_RATE = audio.AudioSamplingRate.SAMPLE_RATE_48000;
  static SAMPLE_FORMAT = audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE;

  static AUDIO_CUT = "AUDIO_CUT"
  static AUDIO_CHANGE = "AUDIO_CHANGE"
  static AUDIO_READ = "AUDIO_READ"
  static AUDIO_MERGE = "AUDIO_MERGE"
  static AUDIO_UPDATED = "AUDIO_UPDATED"
  static FLAG = "FLAG"
  static AUDIO_SAVE_ORDER_INFO = "AudioSaveOrderInfo"
  static AUDIO_UNIT_PRICE_PER_CHAR = 0.1


  // 免费次数
  static FREE_NUM = 10

  static APP_NAME = '标准扫描王'


}