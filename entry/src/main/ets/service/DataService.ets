import { DataStore } from '../utils/DataStore';

// 数据服务类，用于初始化数据存储
export class DataService {
  private static instance: DataService;

  private constructor() {
  }

  static getInstance(): DataService {
    if (!DataService.instance) {
      DataService.instance = new DataService();
    }
    return DataService.instance;
  }

  async init(context: Context): Promise<void> {
    // 初始化数据存储
    await DataStore.getInstance().init(context);
  }
}
