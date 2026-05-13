import { Product, ProductVersion, ProductColor } from '../model/Product';

// 模拟商品数据
// 图片文件放在 resources/base/media/ 目录下
export const PRODUCTS: Product[] = [
  new Product(
    '1',
    'REDMI K90 Pro Max',
    5499,
    'redmi_k90_pro_max',  // 使用 redmi_k90_pro_max.png
    '第五代 骁龙®8至尊版｜超级像素护眼屏｜2.1 立体声 豪华三扬丨Sound by Bose 联合调音｜5X 潜望长焦',
    100,
    1288,
    [
      new ProductVersion('12GB+256GB', 5499),
      new ProductVersion('12GB+512GB', 5999),
      new ProductVersion('16GB+512GB', 6299),
      new ProductVersion('16GB+1TB', 6799),
      new ProductVersion('冠军版', 7999)
    ],
    [
      new ProductColor('冠军版白色', 'redmi_k90_pro_max')
    ]
  ),
  new Product(
    '2',
    'REDMI K90',
    2899,
    'redmi_k90',  // 使用 redmi_k90.png
    '骁龙®8至尊版 ｜超级像素护眼屏｜超线性对称立体双扬丨Sound by Bose 联合调音｜一体化冷雕工艺',
    150,
    2567,
    [
      new ProductVersion('12GB+256GB', 2899),
      new ProductVersion('12GB+512GB', 3199),
      new ProductVersion('16GB+256GB', 3299),
      new ProductVersion('16GB+512GB', 3599),
      new ProductVersion('16GB+1TB', 3999)
    ],
    [
      new ProductColor('白色', 'redmi_k90'),
      new ProductColor('黑色', 'redmi_k90'),
      new ProductColor('水蓝色', 'redmi_k90'),
      new ProductColor('浅紫色', 'redmi_k90')
    ]
  ),
  new Product(
    '3',
    'Xiaomi 14',
    3499,
    'xiaomi_14',  // 使用 xiaomi_14.png
    '徕卡光学Summilux镜头｜光影猎人900影像传感器 | 75mm徕卡浮动长焦 | 小米澎湃OS ｜第三代骁龙®8移动平台｜小米环形冷泵',
    80,
    3456,
    [
      new ProductVersion('16GB+1TB', 3499)
    ],
    undefined
  ),
  new Product(
    '4',
    'REDMI K80 至尊版',
    2399,
    'redmi_k80_ultra',  // 使用 redmi_k80_ultra.png
    '天玑9400+|独显芯片 D2|3D 冰封循环冷泵|144Hz高刷|小米青山护眼护眼|7410mAh 小米金沙江电池|大师级同轴对称双扬|超宽频赛博马达',
    120,
    5678,
    [
      new ProductVersion('12GB+256GB', 2399),
      new ProductVersion('12GB+512GB', 2599),
      new ProductVersion('16GB+256GB', 2699),
      new ProductVersion('16GB+512GB', 2899),
      new ProductVersion('16GB+1TB', 3199)
    ],
    [
      new ProductColor('砂岩灰', 'redmi_k80_ultra'),
      new ProductColor('月岩白', 'redmi_k80_ultra'),
      new ProductColor('冰锋蓝', 'redmi_k80_ultra'),
      new ProductColor('云杉绿', 'redmi_k80_ultra')
    ]
  ),
  new Product(
    '5',
    'Xiaomi 14 Ultra',
    4499,
    'xiaomi_14_ultra',  // 使用 xiaomi_14_ultra.png
    '「国补至高优惠500元，限商城APP可享，至高24期免息」徕卡光学 Summilux 镜头，第三代骁龙®8移动平台',
    60,
    2345,
    [
      new ProductVersion('12GB+256GB', 4499),
      new ProductVersion('16GB+512GB', 4999),
      new ProductVersion('16GB+1TB', 5499),
      new ProductVersion('钛金属特别版', 5999)
    ],
    [
      new ProductColor('龙晶蓝', 'xiaomi_14_ultra'),
      new ProductColor('黑色', 'xiaomi_14_ultra'),
      new ProductColor('白色', 'xiaomi_14_ultra')
    ]
  ),
  new Product(
    '6',
    'Xiaomi 15S Pro',
    5499,
    'xiaomi_15s_pro',  // 使用 xiaomi_15s_pro.png
    '玄戒® O1 3nm 旗舰处理器 | 小米 15周年特别设计 | 徕卡光学 Summilux 全焦段三摄 | 6100 mAh 小米金沙江电池 | 2K 低功耗超级阳光屏 | 小米首发 全焦段 4K 夜景视频',
    90,
    1234,
    [
      new ProductVersion('16GB+512GB', 5499),
      new ProductVersion('16GB+1TB', 5999)
    ],
    [
      new ProductColor('远空蓝', 'xiaomi_15s_pro'),
      new ProductColor('龙鳞纤维版', 'xiaomi_15s_pro')
    ]
  ),
  new Product(
    '7',
    'Xiaomi Civi 5 Pro',
    2699,
    'xiaomi_civi_5_pro',  // 使用 xiaomi_civi_5_pro.png
    '徕卡光学 Summilux 高速镜头，6000mAh 小米金沙江电池',
    150,
    4567,
    [
      new ProductVersion('12GB+256GB', 2699),
      new ProductVersion('12GB+512GB', 2999),
      new ProductVersion('16GB+512GB', 3299)
    ],
    [
      new ProductColor('星云紫', 'xiaomi_civi_5_pro'),
      new ProductColor('冰美式', 'xiaomi_civi_5_pro'),
      new ProductColor('樱花粉', 'xiaomi_civi_5_pro'),
      new ProductColor('白色', 'xiaomi_civi_5_pro'),
      new ProductColor('黑色', 'xiaomi_civi_5_pro')
    ]
  ),
  new Product(
    '8',
    'Xiaomi MIX Flip 2',
    5999,
    'xiaomi_mix_flip_2',  // 使用 xiaomi_mix_flip_2.png
    '4.01英寸多功能超大外屏|5165mAh小米金沙江电池|骁龙 8 至尊版移动平台|徕卡光学Summilux镜头|双VC立体散热系统|超平整折痕认证',
    70,
    890,
    [
      new ProductVersion('12GB+512GB 定制版', 6499),
      new ProductVersion('12GB+256GB 定制版', 5999),
      new ProductVersion('钻石限定版', 7999),
      new ProductVersion('12GB+256GB', 5999),
      new ProductVersion('12GB+512GB', 6499),
      new ProductVersion('16GB+1TB', 6999)
    ],
    [
      new ProductColor('丹霞紫', 'xiaomi_mix_flip_2'),
      new ProductColor('流金粉', 'xiaomi_mix_flip_2'),
      new ProductColor('影青色', 'xiaomi_mix_flip_2'),
      new ProductColor('钛金属色', 'xiaomi_mix_flip_2'),
      new ProductColor('熔岩橙', 'xiaomi_mix_flip_2'),
      new ProductColor('深海蓝', 'xiaomi_mix_flip_2'),
      new ProductColor('寒武岩灰', 'xiaomi_mix_flip_2'),
      new ProductColor('宝石绿', 'xiaomi_mix_flip_2')
    ]
  ),
  new Product(
    '9',
    'Xiaomi Civi 3',
    1799,
    'xiaomi_civi_3',  // 使用 xiaomi_civi_3.png
    '双生双色设计 | 前置仿生双主摄 | 原生质感人像 | 超轻薄好手感 | 天玑8200-Ultra高性能处理器 | 4500mAh大电池',
    200,
    6789,
    [
      new ProductVersion('12GB+256GB', 1799),
      new ProductVersion('12GB+512GB', 1999),
      new ProductVersion('16GB+1TB', 2299)
    ],
    [
      new ProductColor('玫瑰紫', 'xiaomi_civi_3'),
      new ProductColor('椰子灰', 'xiaomi_civi_3'),
      new ProductColor('薄荷绿', 'xiaomi_civi_3'),
      new ProductColor('奇遇金', 'xiaomi_civi_3')
    ]
  ),
  new Product(
    '10',
    'REDMI Note 15',
    1099,
    'redmi_note_15',  // 使用 redmi_note_15.png
    '「直播间购机赠小米Type-C耳机」真抗摔 真防水 长续航',
    300,
    12345,
    [
      new ProductVersion('8GB+128GB', 1099),
      new ProductVersion('8GB+256GB', 1199),
      new ProductVersion('12GB+256GB', 1299),
      new ProductVersion('6GB+128GB', 999)
    ],
    [
      new ProductColor('子夜黑', 'redmi_note_15'),
      new ProductColor('天青蓝', 'redmi_note_15'),
      new ProductColor('星辉白', 'redmi_note_15')
    ]
  ),
  new Product(
    '11',
    'REDMI Note 15 Pro+',
    2099,
    'redmi_note_15_pro_plus',  // 使用 redmi_note_15_pro_plus.png
    '至高优惠200元真抗摔 真防水 长续航',
    180,
    3456,
    [
      new ProductVersion('12GB+512GB', 2099),
      new ProductVersion('12GB+256GB', 1999),
      new ProductVersion('16GB+512GB', 2299)
    ],
    [
      new ProductColor('子夜黑', 'redmi_note_15_pro_plus'),
      new ProductColor('雪松白', 'redmi_note_15_pro_plus'),
      new ProductColor('天青蓝', 'redmi_note_15_pro_plus'),
      new ProductColor('烟霞紫', 'redmi_note_15_pro_plus')
    ]
  ),
  new Product(
    '12',
    'Redmi Turbo 3',
    1999,
    'redmi_turbo_3',  // 使用 redmi_turbo_3.png
    '性能旋风，席卷而来',
    160,
    5678,
    [
      new ProductVersion('12GB+256GB', 1999),
      new ProductVersion('12GB+512GB', 2199),
      new ProductVersion('16GB+512GB', 2399),
      new ProductVersion('16GB+1TB', 2699)
    ],
    [
      new ProductColor('青刃', 'redmi_turbo_3'),
      new ProductColor('冰钛', 'redmi_turbo_3'),
      new ProductColor('墨晶', 'redmi_turbo_3'),
      new ProductColor('镜瓷白', 'redmi_turbo_3')
    ]
  ),
  new Product(
    '13',
    'Xiaomi MIX Flip',
    5999,
    'xiaomi_mix_flip',  // 使用 xiaomi_mix_flip.png
    '「国家补贴！12GB+256GB版本补贴500元！限商城App可享」4.01英寸多功能超大外屏|徕卡光学Summilux镜头|大师人像|第三代骁龙8|4780mAh 小米金沙江电池',
    75,
    1234,
    [
      new ProductVersion('12GB+256GB', 5999),
      new ProductVersion('12GB+512GB', 6499),
      new ProductVersion('16GB+1TB', 6999)
    ],
    [
      new ProductColor('幻影紫', 'xiaomi_mix_flip'),
      new ProductColor('白色', 'xiaomi_mix_flip'),
      new ProductColor('黑色', 'xiaomi_mix_flip'),
      new ProductColor('凤羽纤维版', 'xiaomi_mix_flip')
    ]
  ),
  new Product(
    '14',
    'Redmi K70',
    1899,
    'redmi_k70',  // 使用 redmi_k70.png
    '第二代骁龙8｜小米澎湃OS｜狂暴引擎3.0｜冰封散热系统｜2K 护眼屏｜5000mAh超大电量',
    140,
    7890,
    [
      new ProductVersion('12GB+256GB', 1899),
      new ProductVersion('12GB+512GB', 2099),
      new ProductVersion('16GB+256GB', 2199),
      new ProductVersion('16GB+512GB', 2399),
      new ProductVersion('16GB+1TB', 2699)
    ],
    [
      new ProductColor('墨羽', 'redmi_k70'),
      new ProductColor('晴雪', 'redmi_k70'),
      new ProductColor('竹月蓝', 'redmi_k70'),
      new ProductColor('浅茄紫', 'redmi_k70')
    ]
  ),
  new Product(
    '15',
    'Xiaomi 15 定制版',
    4099,
    'xiaomi_15_custom',  // 使用 xiaomi_15_custom.png
    'Xiaomi 15 定制版',
    50,
    567,
    [
      new ProductVersion('16GB+512GB', 4099),
      new ProductVersion('新春献礼', 4099)
    ],
    [
      new ProductColor('专属定制色', 'xiaomi_15_custom')
    ]
  ),
  new Product(
    '16',
    'Redmi K70 Pro',
    2499,
    'redmi_k70_pro',  // 使用 redmi_k70_pro.jpg
    '第三代骁龙8｜小米澎湃OS｜狂暴引擎3.0｜冰封散热系统｜2K 护眼屏｜5000mAh 超大电量',
    110,
    2345,
    [
      new ProductVersion('12GB+256GB', 2499),
      new ProductVersion('12GB+512GB', 2699),
      new ProductVersion('16GB+256GB', 2799),
      new ProductVersion('16GB+512GB', 2999),
      new ProductVersion('24GB+1TB', 3499),
      new ProductVersion('限量定制版', 3999)
    ],
    [
      new ProductColor('晴雪', 'redmi_k70_pro'),
      new ProductColor('墨羽', 'redmi_k70_pro'),
      new ProductColor('竹月蓝', 'redmi_k70_pro'),
      new ProductColor('黑色', 'redmi_k70_pro'),
      new ProductColor('白色', 'redmi_k70_pro'),
      new ProductColor('岩石青', 'redmi_k70_pro'),
      new ProductColor('雪山粉', 'redmi_k70_pro')
    ]
  )
];

// 获取所有商品
export function getAllProducts(): Product[] {
  return PRODUCTS;
}

// 根据ID获取商品
export function getProductById(id: string): Product | undefined {
  return PRODUCTS.find(product => product.id === id);
}
