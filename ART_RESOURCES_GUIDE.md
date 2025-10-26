# 三国游戏美术资源获取指南

## 需要的武将插画

本游戏需要7位三国武将的二次元女性向角色插画：

1. **刘备** (Liu Bei) - 仁德为本的辅助型武将
2. **关羽** (Guan Yu) - 忠义勇猛的攻击型武将
3. **张飞** (Zhang Fei) - 勇猛善战的爆发型武将
4. **诸葛亮** (Zhuge Liang) - 神机妙算的策略型武将
5. **曹操** (Cao Cao) - 雄才大略的策略型武将
6. **孙权** (Sun Quan) - 江东稳固的辅助型武将
7. **吕布** (Lv Bu) - 无双战力的爆发型武将

## 推荐的免费美术资源网站

### 1. Pixabay (https://pixabay.com/)
- 完全免费，可商用
- 搜索关键词：`anime girl warrior`, `anime character`, `fantasy anime girl`

### 2. Pexels (https://www.pexels.com/)
- 高质量免费图片
- 搜索：`anime`, `warrior`, `character design`

### 3. Unsplash (https://unsplash.com/)
- 免费高分辨率图片
- 虽然动漫风格较少，但可以找到一些艺术作品

### 4. OpenGameArt (https://opengameart.org/)
- 专门为游戏提供的免费美术资源
- 搜索：`character`, `portrait`, `anime`

### 5. itch.io (https://itch.io/game-assets/free)
- 大量免费游戏素材
- 许多角色立绘和头像

### 6. Kenney (https://kenney.nl/)
- 免费游戏素材库
- 虽然不是二次元风格，但有很多角色素材

## AI生成工具（免费选项）

### 1. Stable Diffusion (在线版本)
- **DreamStudio** (https://beta.dreamstudio.ai/) - 注册送免费额度
- **Hugging Face Spaces** - 免费使用Stable Diffusion
- 提示词示例：
  - `anime girl warrior, long hair, traditional chinese armor, beautiful, detailed`
  - `female version of guan yu, anime style, red dress, holding sword`

### 2. Bing Image Creator (https://www.bing.com/create)
- 微软提供的免费AI绘画工具
- 基于DALL-E 3，效果很好
- 每天有免费额度

### 3. Leonardo.ai (https://leonardo.ai/)
- 注册后每天有免费额度
- 适合生成游戏角色

### 4. Playground AI (https://playground.com/)
- 每天有免费生成次数
- 适合二次元风格

## 推荐的提示词模板（用于AI生成）

```
# 刘备
anime girl, gentle and kind expression, light blue hanfu dress, long flowing hair, 
chinese three kingdoms style, benevolent leader, soft colors, detailed portrait, 
high quality, 4k

英姿飒爽的刘备身着银鳞甲胄，双剑流转金色辉光，粉樱色长发随风飘扬，背后浮现仁义字样的水墨光环，脚踏燃烧的卢战马，背景桃林飘落的花瓣化作战略阵图，赛璐璐画风融合数码粒子特效。每一个武将都是女性二次元角色，最好体现自身鲜明的性格和形象，风格统一，最好都是身材火辣。anime girl, gentle and kind expression, long flowing hair, chinese three kingdoms style, benevolent leader, soft colors, detailed portrait, high quality, 4k

# 关羽
anime girl warrior, long red hair, green dress with armor, holding guan dao weapon, 
loyal and brave expression, chinese style, red and green color scheme, detailed, 
portrait art
冷艳关羽倒提青龙偃月刀，翠绿战袍缀满龙鳞纹路，酒红高马尾缠绕火焰流光，丹凤眼透着傲视群雄的气势，脚下踩着碎裂的敌阵战鼓，水墨风格的血色蒸汽在周身升腾

# 张飞
anime girl warrior, fierce expression, dark armor, strong and brave, short black hair, 
tiger motif, dynamic pose, chinese three kingdoms, detailed portrait
狂气张飞手持丈八蛇矛，玄黑虎纹战甲迸发紫色电光，深蓝短发间跃动雷云，赤足踏碎青石地面，背景酒坛爆裂溅出琥珀色液态能量，漫画式速度线环绕着暴走的战斗姿态

# 诸葛亮
anime girl strategist, white robes, feather fan, intelligent expression, long hair, 
elegant, mystical aura, chinese ancient style, wise and calm, detailed portrait

# 曹操
anime girl emperor, regal purple and black outfit, crown or ornaments, ambitious expression,
commanding presence, chinese royal style, detailed, majestic

# 孙权
anime girl leader, blue and white outfit, calm and strategic, water motif, 
elegant appearance, chinese noble style, detailed portrait

# 吕布
anime girl warrior, powerful and fierce, red and black armor, holding halberd, 
beautiful but dangerous, dramatic pose, chinese warrior style, detailed
```

## 图片规格要求

- **格式**: PNG（支持透明背景）或 JPG
- **分辨率**: 至少 512x512 像素，推荐 1024x1024
- **比例**: 正方形或竖版（3:4也可以）
- **文件大小**: 建议不超过2MB以保证加载速度

## 文件命名规范

将下载或生成的图片按以下命名保存到 `resources/generals/` 文件夹：

```
liu_bei.png       - 刘备
guan_yu.png       - 关羽
zhang_fei.png     - 张飞
zhuge_liang.png   - 诸葛亮
cao_cao.png       - 曹操
sun_quan.png      - 孙权
lv_bu.png         - 吕布
```

## 快速开始步骤

1. **使用Bing Image Creator（最简单）**
   - 访问 https://www.bing.com/create
   - 使用微软账号登录
   - 复制上面的提示词（修改为中文或英文）
   - 生成图片并下载
   - 将图片重命名并放入 `resources/generals/` 文件夹

2. **使用免费图库**
   - 在Pixabay搜索 "anime warrior girl"
   - 选择7张风格一致的角色图片
   - 下载后重命名
   - 放入 `resources/generals/` 文件夹

3. **导入Godot**
   - 图片会自动被Godot导入
   - 游戏代码已经配置好，会自动加载这些图片

## 版权注意事项

- ✅ 使用标注为"CC0"、"Public Domain"或"Free for commercial use"的图片
- ✅ 使用AI生成的图片（确认平台允许商用）
- ⚠️ 注意查看具体的许可协议
- ❌ 不要使用有版权的动漫角色图片（如知名动漫角色）

## 备用方案：使用占位图

如果暂时找不到合适的图片，可以：
1. 使用纯色背景+文字作为临时占位
2. 游戏已经配置了回退方案，即使没有图片也能正常运行
3. 后续随时可以替换为正式的美术资源

## 社区资源

可以在以下社区寻求帮助或委托创作：
- Reddit: r/gamedev, r/PixelArt
- Discord: Godot Engine 社区
- 国内: B站、小红书搜索"游戏美术资源"

---

**提示**: 建议先用AI生成工具快速生成一套风格统一的角色图，这样最省时间且效果最好！

