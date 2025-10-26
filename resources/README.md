# 游戏资源文件夹

## 文件夹结构

```
resources/
├── generals/              # 武将插画资源
│   ├── liu_bei.png
│   ├── guan_yu.png
│   ├── zhang_fei.png
│   ├── zhuge_liang.png
│   ├── cao_cao.png
│   ├── sun_quan.png
│   └── lv_bu.png
├── backgrounds/           # 游戏背景图
│   └── game_background.png (或 .jpg)
└── ui/                    # UI相关资源
```

## 如何添加资源

### 添加武将插画

1. 准备7张武将插画（二次元女性向风格）
2. 将图片命名为上述格式
3. 放入 `generals/` 文件夹
4. Godot会自动导入并在游戏中显示

### 添加游戏背景

1. 准备一张背景图（推荐1920x1080）
2. 命名为 `game_background.png` 或 `game_background.jpg`
3. 放入 `backgrounds/` 文件夹
4. 重启游戏即可看到新背景

## 获取美术资源

- 武将插画：参考 `ART_RESOURCES_GUIDE.md` 或 `QUICK_START_ART.md`
- 游戏背景：参考 `BACKGROUND_GUIDE.md`

## 注意事项

- 如果没有添加插画，游戏会自动使用彩色占位图
- 建议使用风格统一的插画以保证视觉一致性
- 图片文件大小建议不超过2MB

