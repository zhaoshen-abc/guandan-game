# 游戏资源文件夹

## 文件夹结构

```
resources/
├── generals/          # 武将插画资源
│   ├── liu_bei.png
│   ├── guan_yu.png
│   ├── zhang_fei.png
│   ├── zhuge_liang.png
│   ├── cao_cao.png
│   ├── sun_quan.png
│   └── lv_bu.png
└── ui/                # UI相关资源
```

## 如何添加武将插画

1. 准备7张武将插画（二次元女性向风格）
2. 将图片命名为上述格式
3. 放入 `generals/` 文件夹
4. Godot会自动导入并在游戏中显示

## 获取美术资源

请参考项目根目录的 `ART_RESOURCES_GUIDE.md` 文件，里面有详细的资源获取指南。

## 注意事项

- 如果没有添加插画，游戏会自动使用彩色占位图
- 建议使用风格统一的插画以保证视觉一致性
- 图片文件大小建议不超过2MB

