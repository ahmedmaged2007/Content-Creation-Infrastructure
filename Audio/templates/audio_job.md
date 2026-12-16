# قالب الصوت — معبّى كمثال

مشروع المثال: فيديو ٤٠ ثانية عن النمل. الملفات بتتحفظ في `projects/ant-40s/audio/`.

## ١) التثبيت مرة واحدة

```bash
python3 -m pip install --upgrade faster-whisper edge-tts stable-ts noisereduce
# Piper (اختياري، تشغيل محلي بالكامل)
python3 -m pip install piper-tts
ffmpeg -version   # لازم يكون موجود
```

## ٢) توليد التعليق الصوتي

### الطريق الأول: edge-tts (أسرع، صوت مصري جاهز)

```bash
cd projects/ant-40s
# مقطع لكل قسم من السكريبت
edge-tts --voice ar-EG-ShakirNeural --rate=+8% \
  --text "نملة واحدة تقدر تشيل وزنها خمسين مرة. تخيّل انت شلت خمسين مرة وزنك." \
  --write-media audio/01_hook.mp3

edge-tts --voice ar-EG-ShakirNeural --rate=+8% \
  --text "النملة مش قوية لأنها كبيرة، هي صغيرة ووزنها خفيف، ونسبة العضلة لجسمها عالية." \
  --write-media audio/02_body.mp3
```

`--rate=+8%` بيقرّب السرعة من إيقاع الكلام الطبيعي في الشورتس. جرّب `+0%` الأول وقارن.

### الطريق الثاني: Piper (محلي بالكامل، بلا إنترنت)

```bash
# تحميل صوت عربي مرة واحدة
mkdir -p ~/.local/share/piper && cd ~/.local/share/piper
# الصوت العربي: ar_JO-kareem
# (نزّل ملف .onnx ومعاه .onnx.json من صفحة الإصدارات في مستودع rhasspy/piper)
echo "نملة واحدة تقدر تشيل وزنها خمسين مرة." | \
  piper --model ~/.local/share/piper/ar_JO-kareem-medium.onnx --output_file out.wav
```

جودة Piper أقل من edge-tts في العربي، بس بيشتغل أوفلاين ومفيش أي اعتماد على خدمة.

## ٣) التنظيف

```bash
# تخفيف الضوضاء لو التسجيل فيه هواء
python3 - <<'PY'
import noisereduce as nr, soundfile as sf
x, sr = sf.read("audio/01_hook_raw.wav")
y = nr.reduce_noise(y=x, sr=sr, stationary=False, prop_decrease=0.7)
sf.write("audio/01_hook.wav", y, sr)
PY
```

قاعدة: `prop_decrease` بين ٠.٥ و ٠.٨. أعلى من كده بيبدأ يقطع في نهايات الكلام.

## ٤) التفريغ والتوقيتات

```bash
# تفريغ بتوقيت لكل كلمة → SRT
python3 - <<'PY'
from faster_whisper import WhisperModel
m = WhisperModel("large-v3", device="cpu", compute_type="int8")
segs, _ = m.transcribe("audio/full.wav", language="ar", vad_filter=True,
                       word_timestamps=True)
for i, s in enumerate(segs, 1):
    print(f"{i}\n{s.start:.2f} --> {s.end:.2f}\n{s.text.strip()}\n")
PY
```

`large-v3` مع `int8` هو التوازن الصح على CPU: جودة عالية واستهلاك معقول. لو الجهاز بطيء، `medium` بيقلل الوقت للنص.

## ٥) تجميع الصوت النهائي

```bash
# دمج المقاطع بترتيبها
printf "file 'audio/01_hook.wav'\nfile 'audio/02_body.wav'\n" > audio/list.txt
ffmpeg -y -f concat -safe 0 -i audio/list.txt -c copy audio/full.wav

# تطبيع الجهارة لمعيار المنصات (حوالي -16 LUFS)
ffmpeg -y -i audio/full.wav -af "loudnorm=I=-16:TP=-1.5:LRA=11" -ar 48000 audio/full_master.wav
```

## ٦) المخرجات المتوقعة

| الملف | إيه هو |
|---|---|
| `audio/01_hook.wav` … | مقاطع التعليق الصوتي النهائية |
| `audio/full_master.wav` | الصوت المجمّع بعد التطبيع |
| `audio/subs.srt` | الترجمة بتوقيتات، جاهزة للحرق |

## ٧) فحص قبل التسليم

- مدة `full_master.wav` = مجموع مدد المقاطع (± ٠.٠٥ ثانية).
- مفيش قطع في أول أو آخر أي مقطع.
- الترجمة تطابق الصوت كلمة بكلمة، خصوصًا أسماء الأعلام والأرقام.
