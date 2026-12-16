# قالب الصور — معبّى كمثال

مشروع المثال: فيديو ٤٠ ثانية عن النمل. الصور بتتحفظ في `projects/ant-40s/visuals/` بمقاس ١٠٨٠×١٨٢٠ أو أكبر، ونسبة ٩:١٦.

## ١) ستايل ثابت للمشروع كله

الستايل المكتوب مرة واحدة وبيدخل في كل برومبت، عشان المشاهد تبان من نفس العالم:

> illustrated editorial style, warm golden hour light, shallow depth of field, muted earth tones, no text, no faces, vertical 9:16 composition, clean negative space at the bottom third for subtitles

## ٢) برومبت لكل مشهد

| المشهد | البرومبت (يضاف للستايل فوق) | الحركة في المونتاج |
|---|---|---|
| 1 | extreme close-up of a single ant carrying a crumb on cracked dry ground, macro photography look | زووم داخلي بطيء ٤٪ |
| 2 | tiny ant next to a large seed, size contrast, soft bokeh background | زووم خارجي بطيء |
| 3 | busy street pavement from very low angle, blurred feet far in the background | حركة أفقية بسيطة |
| 4 | diagram-like flat illustration of muscle-to-body-weight ratio, abstract shapes | ثابت + ظهور تدريجي |
| 5 | ant colony trail across a stone wall, warm side light | زووم داخلي |
| 6 | empty warm gradient background for the end card | ثابت |

قاعدة: كل برومبت فيه **الستايل + المشهد + اللي ممنوع** (`no text, no logos, no real people`).

## ٣) بطاقة النص العربي (بترسم بالكود، مش بالموديل)

مواصفات البطاقة:

- المقاس: ١٠٨٠×١٩٢٠، الخلفية صورة + طبقة تعتيم سوداء بشفافية ٤٥٪.
- النص: خط عربي واضح (Amiri أو Noto Naskh Arabic أو Cairo)، حجم ٦٤–٧٢.
- اتجاه النص من اليمين لليسار، مع توصيل الحروف (libraqm أو arabic_reshaper + bidi).
- الهامش الجانبي ٩٠ بكسل على الأقل، والنص في وسط الشاشة أو الثلث الأعلى.
- سطر المصدر أو الحقوق تحت بخط لاتيني، مش عربي.

مثال Pillow مع libraqm:

```python
from PIL import Image, ImageDraw, ImageFont
img = Image.new("RGB", (1080, 1920), (20, 20, 24))
d = ImageDraw.Draw(img)
font = ImageFont.truetype("fonts/Amiri-Bold.ttf", 68)
d.text((1080 // 2, 1920 // 2), "نملة واحدة تقدر تشيل خمسين مرة وزنها",
       font=font, fill=(255, 255, 255), anchor="mm", direction="rtl", language="ar")
img.save("visuals/card_01.png")
```

لو `direction="rtl"` رفض يشتغل، معناها إن Pillow مبني بدون libraqm، وساعتها استخدم:

```python
import arabic_reshaper
from bidi.algorithm import get_display
text = get_display(arabic_reshaper.reshape("نملة واحدة تقدر تشيل خمسين مرة وزنها"))
```

## ٤) إزالة الخلفية وتحسين الجودة

```bash
rembg i visuals/raw_01.png visuals/cut_01.png          # إزالة خلفية
realesrgan-ncnn-vulkan -i visuals/raw_01.png -o visuals/up_01.png -n realesrgan-x4plus
```

## ٥) سجل الصور (إلزامي)

كل صورة بتتسجل في `visuals/SOURCES.md`:

| الملف | المصدر | الرخصة | ملاحظة |
|---|---|---|---|
| card_01.png | توليد محلي (FLUX.1-schnell) | Apache-2.0 | مولّد بالكامل → لابل محتوى مولّد |
| photo_04.jpg | Wikimedia Commons — اسم المصور | CC BY 4.0 | سطر الحقوق محروق في الصورة |

## ٦) فحص قبل التسليم

- كل صورة بنسبة ٩:١٦ بدون تمدد.
- مفيش نص مولّد من الموديل (بيطلع مشوّه في العربي دايمًا).
- العربي متوصل ومقروء على الشاشة الصغيرة، واتفرجت على الصورة نفسها.
