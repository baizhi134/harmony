import preferences from '@ohos.data.preferences';
import { Product, CartItem } from '../model/Product';
import { Order, OrderItem, OrderStatus } from '../model/Order';
import { BusinessError } from '@kit.BasicServicesKit';

// 购物车数据接口
interface CartItemData {
  productId: string;
  productName: string;
  productPrice: number;
  productImage: string;
  productDescription: string;
  productStock: number;
  productSales: number;
  quantity: number;
}

// 订单数据接口
interface OrderData {
  id: string;
  items: OrderItemData[];
  totalAmount: number;
  receiverName: string;
  receiverPhone: string;
  receiverAddress: string;
  paymentMethod: string;
  status: string;
  createTime: string;
  userPhone?: string; // 订单所属账号
}

interface OrderItemData {
  productId: string;
  productName: string;
  productPrice: number;
  productImage: string;
  productDescription: string;
  productStock: number;
  productSales: number;
  quantity: number;
}

// 用户信息接口
interface UserInfo {
  name: string;
  phone: string;
  address: string;
  password?: string; // 可选密码
}

// 登录状态
interface LoginStatus {
  loggedIn: boolean;
  phone?: string;
}

// 数据持久化管理类
export class DataStore {
  private static instance: DataStore;
  private context: Context | null = null;
  private preferences?: preferences.Preferences;
  private readonly STORE_NAME = 'ShopData';
  private readonly CART_KEY = 'cart';
  private readonly ORDERS_KEY = 'orders';
  private readonly USER_INFO_KEY = 'userInfo';
  private readonly LOGIN_STATUS_KEY = 'loginStatus';
  private readonly USERS_KEY = 'users'; // 多账号信息存储

  private constructor() {
  }

  static getInstance(): DataStore {
    if (!DataStore.instance) {
      DataStore.instance = new DataStore();
    }
    return DataStore.instance;
  }

  // 初始化数据存储
  async init(context: Context): Promise<void> {
    this.context = context;
    try {
      this.preferences = await preferences.getPreferences(context, this.STORE_NAME);
    } catch (err) {
      console.error('Failed to get preferences:', err);
    }
  }

  // 保存购物车数据
  async saveCart(cartItems: CartItem[]): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      const cartData: CartItemData[] = cartItems.map(item => {
        const data: CartItemData = {
          productId: item.product.id,
          productName: item.product.name,
          productPrice: item.product.price,
          productImage: item.product.image,
          productDescription: item.product.description,
          productStock: item.product.stock,
          productSales: item.product.sales,
          quantity: item.quantity
        };
        return data;
      });
      await this.preferences.put(this.CART_KEY, JSON.stringify(cartData));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to save cart:', err);
    }
  }

  // 获取购物车数据
  async getCart(): Promise<CartItem[]> {
    if (!this.preferences) {
      return [];
    }
    try {
      const cartStr = await this.preferences.get(this.CART_KEY, '[]') as string;
      const cartData: CartItemData[] = JSON.parse(cartStr) as CartItemData[];
      return cartData.map((item: CartItemData) => {
        const product = new Product(
          item.productId,
          item.productName,
          item.productPrice,
          item.productImage,
          item.productDescription,
          item.productStock,
          item.productSales
        );
        return new CartItem(product, item.quantity);
      });
    } catch (err) {
      console.error('Failed to get cart:', err);
      return [];
    }
  }

  // 清空购物车
  async clearCart(): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      await this.preferences.delete(this.CART_KEY);
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to clear cart:', err);
    }
  }

  // 保存订单
  async saveOrder(order: Order): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      const orders = await this.getOrders();
      const login = await this.getLoginStatus();
      const userPhone = login.phone ?? '';
      const itemsData: OrderItemData[] = order.items.map(item => {
        const itemData: OrderItemData = {
          productId: item.product.id,
          productName: item.product.name,
          productPrice: item.product.price,
          productImage: item.product.image,
          productDescription: item.product.description,
          productStock: item.product.stock,
          productSales: item.product.sales,
          quantity: item.quantity
        };
        return itemData;
      });
      
      const orderData: OrderData = {
        id: order.id,
        items: itemsData,
        totalAmount: order.totalAmount,
        receiverName: order.receiverName,
        receiverPhone: order.receiverPhone,
        receiverAddress: order.receiverAddress,
        paymentMethod: order.paymentMethod,
        status: order.status,
        createTime: order.createTime,
        userPhone: userPhone
      };
      orders.push(orderData);
      await this.preferences.put(this.ORDERS_KEY, JSON.stringify(orders));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to save order:', err);
    }
  }

  // 获取所有订单
  async getOrders(): Promise<OrderData[]> {
    if (!this.preferences) {
      return [];
    }
    try {
      const ordersStr = await this.preferences.get(this.ORDERS_KEY, '[]') as string;
      const allOrders = JSON.parse(ordersStr) as OrderData[];
      const login = await this.getLoginStatus();
      const phone = login.phone ?? '';
      if (!phone) {
        return [];
      }
      // 只返回当前用户的订单；兼容旧数据（无 userPhone 时视为当前用户的历史订单，可选择过滤掉）
      return allOrders.filter(o => !o.userPhone || o.userPhone === phone);
    } catch (err) {
      console.error('Failed to get orders:', err);
      return [];
    }
  }

  // 获取订单详情
  async getOrderById(orderId: string): Promise<Order | null> {
    const orders = await this.getOrders();
    const orderData = orders.find(o => o.id === orderId);
    if (!orderData) {
      return null;
    }

    const items = orderData.items.map((item: OrderItemData) => {
      const product = new Product(
        item.productId,
        item.productName,
        item.productPrice,
        item.productImage,
        item.productDescription,
        item.productStock,
        item.productSales
      );
      return new OrderItem(product, item.quantity);
    });

    const order = new Order(
      orderData.id,
      items,
      orderData.totalAmount,
      orderData.receiverName,
      orderData.receiverPhone,
      orderData.receiverAddress,
      orderData.paymentMethod
    );
    order.status = orderData.status as OrderStatus;
    order.createTime = orderData.createTime;
    return order;
  }

  // 保存用户信息
  // 获取当前登录手机号
  private async getCurrentPhone(): Promise<string> {
    const login = await this.getLoginStatus();
    return login.phone ?? '';
  }

  // 获取全部用户映射
  private async getAllUsers(): Promise<Record<string, UserInfo>> {
    if (!this.preferences) {
      return {};
    }
    try {
      const usersStr = await this.preferences.get(this.USERS_KEY, '{}') as string;
      return JSON.parse(usersStr) as Record<string, UserInfo>;
    } catch (err) {
      console.error('Failed to get users:', err);
      return {};
    }
  }

  // 保存全部用户映射
  private async saveAllUsers(users: Record<string, UserInfo>): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      await this.preferences.put(this.USERS_KEY, JSON.stringify(users));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to save users:', err);
    }
  }

  // 迁移用户手机号
  async migrateUserPhone(oldPhone: string, newPhone: string, userInfo: UserInfo): Promise<void> {
    if (!this.preferences) {
      return;
    }
    if (!newPhone) {
      return;
    }
    const users = await this.getAllUsers();
    const updated: Record<string, UserInfo> = {};
    Object.keys(users).forEach(key => {
      if (key !== oldPhone) {
        updated[key] = users[key];
      }
    });
    updated[newPhone] = userInfo;
    await this.saveAllUsers(updated);
    await this.preferences.put(this.USER_INFO_KEY, JSON.stringify(userInfo));
    await this.preferences.flush();
  }

  // 保存指定用户信息
  async saveUserInfo(name: string, phone: string, address: string, password?: string): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      const users = await this.getAllUsers();
      const userInfo: UserInfo = { name, phone, address, password };
      users[phone] = userInfo;
      await this.saveAllUsers(users);
      // 兼容旧的单用户存储（可选）
      await this.preferences.put(this.USER_INFO_KEY, JSON.stringify(userInfo));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to save user info:', err);
    }
  }

  // 获取用户信息
  async getUserInfo(): Promise<UserInfo | null> {
    const phone = await this.getCurrentPhone();
    return this.getUserByPhone(phone);
  }

  // 按手机号获取用户
  async getUserByPhone(phone: string): Promise<UserInfo | null> {
    if (!this.preferences) {
      return null;
    }
    if (!phone) {
      return null;
    }
    try {
      const users = await this.getAllUsers();
      if (users[phone]) {
        return users[phone];
      }
      // 兼容旧数据
      const userInfoStr = await this.preferences.get(this.USER_INFO_KEY, '') as string;
      if (userInfoStr) {
        const old = JSON.parse(userInfoStr) as UserInfo;
        if (old.phone === phone) {
          return old;
        }
      }
      return null;
    } catch (err) {
      console.error('Failed to get user info:', err);
      return null;
    }
  }

  // 保存登录状态
  async saveLoginStatus(loggedIn: boolean, phone: string = ''): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      const status: LoginStatus = { loggedIn, phone };
      await this.preferences.put(this.LOGIN_STATUS_KEY, JSON.stringify(status));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to save login status:', err);
    }
  }

  // 获取登录状态
  async getLoginStatus(): Promise<LoginStatus> {
    if (!this.preferences) {
      return { loggedIn: false };
    }
    try {
      const statusStr = await this.preferences.get(this.LOGIN_STATUS_KEY, '') as string;
      if (statusStr) {
        return JSON.parse(statusStr) as LoginStatus;
      }
      return { loggedIn: false };
    } catch (err) {
      console.error('Failed to get login status:', err);
      return { loggedIn: false };
    }
  }

  // 清空当前登录用户的订单
  async clearOrdersForCurrentUser(): Promise<void> {
    if (!this.preferences) {
      return;
    }
    try {
      const ordersStr = await this.preferences.get(this.ORDERS_KEY, '[]') as string;
      const allOrders = JSON.parse(ordersStr) as OrderData[];
      const login = await this.getLoginStatus();
      const phone = login.phone ?? '';
      if (!phone) {
        return;
      }
      const remain = allOrders.filter(o => o.userPhone && o.userPhone !== phone);
      await this.preferences.put(this.ORDERS_KEY, JSON.stringify(remain));
      await this.preferences.flush();
    } catch (err) {
      console.error('Failed to clear orders:', err);
    }
  }
}

