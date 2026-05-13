import { router, promptAction } from '@kit.ArkUI';
import { Product, CartItem, ProductVersion, ProductColor } from '../model/Product';
import { getProductById } from '../data/ProductData';
import { DataStore } from '../utils/DataStore';

@Entry
@Component
struct ProductDetail {
  @State product?: Product = undefined;
  @State quantity: number = 1;
  @State selectedVersion?: ProductVersion = undefined;
  @State selectedColor?: ProductColor = undefined;
  @State currentPrice: number = 0;
  private productId: string = '';

  aboutToAppear(): void {
    const state = router.getState();
    if (state && state.params) {
      const params = state.params as Record<string, Object>;
      this.productId = params['productId'] as string;
    }
    this.product = getProductById(this.productId);
    if (this.product) {
      // 初始化选中的版本和颜色
      if (this.product.versions && this.product.versions.length > 0) {
        this.selectedVersion = this.product.versions[0];
        this.currentPrice = this.selectedVersion.price;
      } else {
        this.currentPrice = this.product.price;
      }
      if (this.product.colors && this.product.colors.length > 0) {
        this.selectedColor = this.product.colors[0];
      }
    }
  }

  async addToCart() {
    if (!this.product) {
      return;
    }

    try {
      const dataStore = DataStore.getInstance();
      const cartItems = await dataStore.getCart();

      // 构建产品名称（包含版本和颜色信息）
      let productName = this.product.name;
      if (this.selectedVersion) {
        productName += ` ${this.selectedVersion.name}`;
      }
      if (this.selectedColor) {
        productName += ` ${this.selectedColor.name}`;
      }

      // 创建包含版本和颜色信息的产品对象
      const productToAdd = new Product(
        this.product.id,
        productName,
        this.currentPrice,
        this.selectedColor ? this.selectedColor.image : this.product.image,
        this.product.description,
        this.product.stock,
        this.product.sales
      );

      // 检查商品是否已在购物车中（使用完整的产品名称作为唯一标识）
      const existingItem = cartItems.find(item => 
        item.product.id === productToAdd.id && 
        item.product.name === productToAdd.name
      );
      if (existingItem) {
        existingItem.quantity += this.quantity;
      } else {
        cartItems.push(new CartItem(productToAdd, this.quantity));
      }

      await dataStore.saveCart(cartItems);

      promptAction.openToast({
        message: '已添加到购物车',
        duration: 2000
      });
    } catch (err) {
      promptAction.openToast({
        message: '添加失败',
        duration: 2000
      });
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor(Color.White)
          .onClick(() => {
            router.back();
          })

        Text('商品详情')
          .fontSize(18)
          .fontColor(Color.White)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#2196F3')
      .alignItems(VerticalAlign.Center)

      if (this.product) {
        Scroll() {
          Column() {
            // 商品图片
            Image($r(`app.media.${this.selectedColor ? this.selectedColor.image : this.product.image}`))
              .width('100%')
              .height(300)
              .objectFit(ImageFit.Contain)
              .backgroundColor('#F5F5F5')

            // 商品信息区域
            Column() {
              // 价格和销量
              Row() {
                Column() {
                  Text(`¥${this.currentPrice}`)
                    .fontSize(28)
                    .fontColor('#FF5722')
                    .fontWeight(FontWeight.Bold)
                  Text('已售' + this.product.sales + '件')
                    .fontSize(14)
                    .fontColor('#999999')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding(16)

              Divider()
                .color('#EEEEEE')

              // 商品名称
              Text(this.product.name)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .padding(16)

              Divider()
                .color('#EEEEEE')

              // 版本选择
              if (this.product.versions && this.product.versions.length > 0) {
                Column() {
                  Row() {
                    Text('选择版本')
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .margin({ bottom: 12 })

                  Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
                    ForEach(this.product.versions, (version: ProductVersion) => {
                      Text(version.name)
                        .fontSize(14)
                        .fontColor(this.selectedVersion?.name === version.name ? Color.White : '#333333')
                        .backgroundColor(this.selectedVersion?.name === version.name ? '#2196F3' : '#F5F5F5')
                        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                        .borderRadius(4)
                        .margin({ right: 12, bottom: 12 })
                        .onClick(() => {
                          this.selectedVersion = version;
                          this.currentPrice = version.price;
                        })
                    })
                  }
                  .width('100%')
                }
                .width('100%')
                .padding(16)
                .alignItems(HorizontalAlign.Start)

                Divider()
                  .color('#EEEEEE')
              }

              // 颜色选择
              if (this.product.colors && this.product.colors.length > 0) {
                Column() {
                  Row() {
                    Text('选择颜色')
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .margin({ bottom: 12 })

                  Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
                    ForEach(this.product.colors, (color: ProductColor) => {
                      Text(color.name)
                        .fontSize(14)
                        .fontColor(this.selectedColor?.name === color.name ? Color.White : '#333333')
                        .backgroundColor(this.selectedColor?.name === color.name ? '#2196F3' : '#F5F5F5')
                        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                        .borderRadius(4)
                        .margin({ right: 12, bottom: 12 })
                        .onClick(() => {
                          this.selectedColor = color;
                        })
                    })
                  }
                  .width('100%')
                }
                .width('100%')
                .padding(16)
                .alignItems(HorizontalAlign.Start)

                Divider()
                  .color('#EEEEEE')
              }

              // 库存信息
              Row() {
                Text('库存')
                  .fontSize(14)
                  .fontColor('#666666')
                Text(`${this.product.stock}件`)
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 'auto' })
              }
              .width('100%')
              .padding(16)

              Divider()
                .color('#EEEEEE')

              // 商品描述
              Column() {
                Text('商品详情')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .width('100%')
                  .margin({ bottom: 12 })

                Text(this.product.description)
                  .fontSize(14)
                  .fontColor('#666666')
                  .lineHeight(24)
              }
              .width('100%')
              .padding(16)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .backgroundColor(Color.White)
            .margin({ top: 10 })
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)

        // 底部操作栏
        Column() {
          // 数量选择行
          Row() {
            Text('数量')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ right: 8 })

            Text('-')
              .fontSize(20)
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .backgroundColor('#F5F5F5')
              .borderRadius(4)
              .onClick(() => {
                if (this.quantity > 1) {
                  this.quantity--;
                }
              })

            Text(this.quantity.toString())
              .fontSize(16)
              .width(40)
              .textAlign(TextAlign.Center)

            Text('+')
              .fontSize(20)
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .backgroundColor('#F5F5F5')
              .borderRadius(4)
              .onClick(() => {
                if (this.quantity < this.product!.stock) {
                  this.quantity++;
                } else {
                  promptAction.openToast({
                    message: '超过库存数量',
                    duration: 2000
                  });
                }
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8 })

          // 按钮行
          Row() {
            // 加入购物车按钮
            Button('加入购物车')
              .fontSize(15)
              .fontColor(Color.White)
              .backgroundColor('#FF9800')
              .borderRadius(8)
              .height(44)
              .layoutWeight(1)
              .margin({ right: 8 })
              .onClick(() => {
                this.addToCart();
              })

            // 立即购买按钮
            Button('立即购买')
              .fontSize(15)
              .fontColor(Color.White)
              .backgroundColor('#2196F3')
              .borderRadius(8)
              .height(44)
              .layoutWeight(1)
              .onClick(() => {
                if (!this.product) {
                  return;
                }
                // 跳转到订单确认页面
                // 构建产品名称（包含版本和颜色信息）
                let productName = this.product.name;
                if (this.selectedVersion) {
                  productName += ` ${this.selectedVersion.name}`;
                }
                if (this.selectedColor) {
                  productName += ` ${this.selectedColor.name}`;
                }

                router.pushUrl({
                  url: 'pages/OrderConfirm',
                  params: {
                    fromCart: false,
                    product: {
                      id: this.product.id,
                      name: productName,
                      price: this.currentPrice,
                      image: this.selectedColor ? this.selectedColor.image : this.product.image,
                      description: this.product.description,
                      stock: this.product.stock,
                      sales: this.product.sales
                    },
                    quantity: this.quantity
                  }
                });
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 12, top: 8 })
        }
        .width('100%')
        .backgroundColor(Color.White)
        .shadow({ radius: 8, color: '#1F000000', offsetY: -2 })
      } else {
        Column() {
          Text('商品不存在')
            .fontSize(16)
            .fontColor('#999999')
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
