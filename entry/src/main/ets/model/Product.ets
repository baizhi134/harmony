// 商品版本信息
export class ProductVersion {
  name: string;  // 版本名称，如 "12GB+256GB"
  price: number; // 该版本的价格

  constructor(name: string, price: number) {
    this.name = name;
    this.price = price;
  }
}

// 商品颜色信息
export class ProductColor {
  name: string;  // 颜色名称，如 "冠军版白色"
  image: string; // 该颜色对应的图片

  constructor(name: string, image: string) {
    this.name = name;
    this.image = image;
  }
}

// 商品数据模型
export class Product {
  id: string;
  name: string;
  price: number;  // 基础价格（最低版本价格）
  image: string;
  description: string;
  stock: number;
  sales: number;
  versions?: ProductVersion[];  // 可选：版本列表
  colors?: ProductColor[];       // 可选：颜色列表

  constructor(id: string, name: string, price: number, image: string, description: string, stock: number, sales: number, versions?: ProductVersion[], colors?: ProductColor[]) {
    this.id = id;
    this.name = name;
    this.price = price;
    this.image = image;
    this.description = description;
    this.stock = stock;
    this.sales = sales;
    this.versions = versions;
    this.colors = colors;
  }
}

// 购物车项
export class CartItem {
  product: Product;
  quantity: number;

  constructor(product: Product, quantity: number) {
    this.product = product;
    this.quantity = quantity;
  }
}
