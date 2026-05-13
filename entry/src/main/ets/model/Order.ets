import { Product } from './Product';

// 订单商品项
export class OrderItem {
  product: Product;
  quantity: number;

  constructor(product: Product, quantity: number) {
    this.product = product;
    this.quantity = quantity;
  }

  getTotalPrice(): number {
    return this.product.price * this.quantity;
  }
}

// 订单状态
export enum OrderStatus {
  PENDING = '待支付',
  PAID = '已支付',
  SHIPPED = '已发货',
  COMPLETED = '已完成',
  CANCELLED = '已取消'
}

// 订单信息
export class Order {
  id: string;
  items: OrderItem[];
  totalAmount: number;
  receiverName: string;
  receiverPhone: string;
  receiverAddress: string;
  paymentMethod: string;
  status: OrderStatus;
  createTime: string;

  constructor(
    id: string,
    items: OrderItem[],
    totalAmount: number,
    receiverName: string,
    receiverPhone: string,
    receiverAddress: string,
    paymentMethod: string
  ) {
    this.id = id;
    this.items = items;
    this.totalAmount = totalAmount;
    this.receiverName = receiverName;
    this.receiverPhone = receiverPhone;
    this.receiverAddress = receiverAddress;
    this.paymentMethod = paymentMethod;
    this.status = OrderStatus.PENDING;
    this.createTime = new Date().toLocaleString('zh-CN');
  }
}

