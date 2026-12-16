# Audio — التعليق الصوتي وتنظيف الصوت والتفريغ

المجلد ده بيغطي المرحلة التانية: تحويل النص المكتوب لصوت نضيف، وتفريغ الصوت لنص بتوقيتات عشان الترجمة.

## الأدوات

| الأداة | بتعمل إيه | الرخصة | تجاري؟ | العربي |
|---|---|---|---|---|
| [Piper](https://github.com/rhasspy/piper) | تعليق صوتي محلي سريع جدًا، بيشتغل على CPU | MIT | آه | فيه صوت عربي `ar_JO-kareem` |
| [edge-tts](https://github.com/rany2/edge-tts) | أصوات نيون مجانية عبر خدمة Edge، مفيش مفتاح API | GPL-3.0 | راجع الترخيص | أصوات مصرية: `ar-EG-SalmaNeural` و `ar-EG-ShakirNeural` |
| [Chatterbox](https://github.com/resemble-ai/chatterbox) | تعليق صوتي متعدد اللغات بجودة عالية | MIT | آه | بيدعم العربي |
| [Coqui TTS](https://github.com/coqui-ai/TTS) | أدوات TTS قديمة وقوية، فيها تدريب على صوتك | MPL-2.0 (المستودع متوقف عن التطوير) | آه | فيه موديلات عربية |
| [F5-TTS](https://github.com/SWivid/F5-TTS) | استنساخ صوت من عينة قصيرة | MIT | آه | تجريبي — يحتاج تجربة قبل الاعتماد |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | تفريغ الصوت لنص بسرعة عالية على CPU | MIT | آه | قوي في العربي |
| [whisper.cpp](https://github.com/ggerganov/whisper.cpp) | نفس التفريغ بأداء خفيف جدًا | MIT | آه | قوي في العربي |
| [WhisperX](https://github.com/m-bain/whisperX) | تفريغ بتوقيت لكل كلمة + تحديد المتحدثين | BSD | آه | بيشتغل مع العربي |
| [stable-ts](https://github.com/jianfch/stable-ts) | توقيتات دقيقة وملفات SRT من Whisper | MIT | آه | آه |
| [DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) | إزالة ضوضاء الخلفية من التسجيل | MIT/Apache-2.0 | آه | مستقل عن اللغة |
| [noisereduce](https://github.com/timsainb/noisereduce) | تخفيف الضوضاء بطريقة بسيطة وسريعة | MIT | آه | مستقل عن اللغة |
| [Demucs](https://github.com/adefossez/demucs) | فصل الغنا عن الموسيقى في ملف واحد | MIT | آه | مستقل عن اللغة |
| [Audiocraft (MusicGen)](https://github.com/facebookresearch/audiocraft) | توليد موسيقى من وصف نصي | MIT للكود، **أوزان الموديل CC-BY-NC** | **لأ، غير تجاري** | مستقل عن اللغة |

قاعدة الصوت: الأوزان هي اللي بتحدد الاستخدام التجاري، مش الكود. MusicGen أوزانها غير تجارية، فبنستخدمها للتجارب بس.

## إزاي بنستخدمه

1. التعليق الصوتي بيتولد مقطع مقطع (قسم لكل ملف WAV) مش ملف واحد، عشان أي تصحيح يبقى رخيص.
2. بعد التوليد: تنظيف ضوضاء لو التسجيل فيه هواء أو همس.
3. التفريغ بيطلع SRT بتوقيتات، وده اللي بيغذي الترجمة المحروقة في الفيديو.
4. الترجمة لازم تطابق الصوت كلمة بكلمة. لو النص اتغير، يتولد الصوت من جديد، مش الترجمة تتعدّل لوحدها.

## القالب

[`templates/audio_job.md`](templates/audio_job.md) — أوامر كاملة معبّية: توليد، تنظيف، تفريغ، ومخرجات بالأسماء.
