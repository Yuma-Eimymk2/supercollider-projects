// A→B→A 構造トラック
// シューゲイザー的theme/lead + ヒップホップ的ベース・ドラム
// ==========================================

s.boot;

// --------------------------------------------------
// マスターボリューム調整
// --------------------------------------------------
s.volume.volume = 3; // +3dB（必要に応じて調整）
// s.volume.gui;     // GUIで調整したい場合

// --------------------------------------------------
// SynthDef: シューゲイザー的パッド（theme用）
// --------------------------------------------------
(
SynthDef(\shoegazePad, {
    arg freq = 440, amp = 0.2, pan = 0, att = 0.3, rel = 1.5,
        detune = 0.008, reverbMix = 0.6;
    var sig, env, voices, wet;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // 複数のデチューンした声でウォールオブサウンド
    voices = Mix.fill(6, { |i|
        var dt = detune * (i - 2.5);
        SinOsc.ar(freq * (1 + dt), 0, amp / 6) +
        Saw.ar(freq * (1 + dt) * 0.5, amp * 0.05)
    });

    // ゆっくりしたモジュレーション
    sig = voices * (1 + (SinOsc.kr(0.3 + (0.1.rand)) * 0.1));

    // ローパスで柔らかく
    sig = LPF.ar(sig, 3000);

    sig = sig * env;
    sig = Pan2.ar(sig, pan);

    // 深いリバーブ
    wet = FreeVerb.ar(sig, mix: 1, room: 0.9, damp: 0.2);
    sig = (sig * (1 - reverbMix)) + (wet * reverbMix);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: ダーク・神聖なトイピアノ風リード
// --------------------------------------------------
(
SynthDef(\shoegazeLead, {
    arg freq = 440, amp = 0.15, pan = 0, att = 0.005, rel = 0.6,
        reverbMix = 0.75, delayMix = 0.4, noiseAmt = 0.12;
    var sig, env, dry, wet, delayed, noise, bell;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // トイピアノ的な硬いアタック + ベル感
    sig = SinOsc.ar(freq, 0, amp * 0.5);

    // 非整数倍音でインハーモニック（トイピアノ/ベル的）
    bell = SinOsc.ar(freq * 2.756, 0, amp * 0.15); // 不協和な倍音
    bell = bell + SinOsc.ar(freq * 5.404, 0, amp * 0.08);
    bell = bell + SinOsc.ar(freq * 8.93, 0, amp * 0.04);
    bell = bell * EnvGen.kr(Env.perc(0.001, rel * 0.4)); // 倍音は速く減衰

    sig = sig + bell;

    // ノイズバースト（アタック時）- ダスティな質感
    noise = HPF.ar(PinkNoise.ar(noiseAmt), 1500);
    noise = noise * EnvGen.kr(Env.perc(0.001, 0.08));
    sig = sig + noise;

    // 低域にも少しノイズ（古い感じ）
    noise = LPF.ar(PinkNoise.ar(noiseAmt * 0.3), 400);
    noise = noise * EnvGen.kr(Env.perc(0.01, 0.15));
    sig = sig + noise;

    // ビットクラッシュ風の粗さ（軽く）
    sig = (sig * 8).round(0.5) / 8;

    // ダークにするためハイカット強め
    sig = LPF.ar(sig, 2500);

    sig = sig * env;

    // ステレオワイド
    dry = [
        DelayN.ar(sig, 0.02, 0.008),
        DelayN.ar(sig, 0.02, 0.018)
    ];

    // 長いディレイ（神聖な残響）
    delayed = CombL.ar(sig, 1.0, 0.666, 3) * delayMix; // 3連符ディレイ
    delayed = delayed + (CombL.ar(sig, 1.0, 0.5, 2.5) * delayMix * 0.5);

    // 深いリバーブ
    wet = FreeVerb.ar(dry + delayed, mix: 1, room: 0.92, damp: 0.15);

    sig = (dry * (1 - reverbMix)) + (wet * reverbMix);
    sig = Balance2.ar(sig[0], sig[1], pan);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: 重いベース（ヒップホップ的）
// --------------------------------------------------
(
SynthDef(\heavyBass, {
    arg freq = 55, amp = 0.5, att = 0.01, rel = 0.6;
    var sig, env, sub;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // 太いサブベース
    sub = SinOsc.ar(freq, 0, amp * 0.8);

    // 少し倍音でキャラクター
    sig = sub + SinOsc.ar(freq * 2, 0, amp * 0.2);
    sig = sig + LPF.ar(Saw.ar(freq, amp * 0.1), 150);

    // 軽いサチュレーション
    sig = (sig * 1.5).tanh * 0.7;

    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: 重いキック（808風）
// --------------------------------------------------
(
SynthDef(\heavyKick, {
    arg amp = 0.6;
    var sig, env, pitchEnv;

    // 長いピッチエンベロープ（808風）
    pitchEnv = EnvGen.kr(Env.perc(0.001, 0.15), levelScale: 40);
    env = EnvGen.kr(Env.perc(0.005, 0.5), doneAction: 2);

    // 低いサイン波
    sig = SinOsc.ar(45 + pitchEnv, 0, amp);

    // サブの追加
    sig = sig + SinOsc.ar(45, 0, amp * 0.3) * EnvGen.kr(Env.perc(0.01, 0.3));

    // アタックのクリック
    sig = sig + LPF.ar(WhiteNoise.ar(amp * 0.25), 300) * EnvGen.kr(Env.perc(0.001, 0.02));

    // サチュレーション
    sig = (sig * 1.3).tanh;

    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: レイドバックスネア
// --------------------------------------------------
(
SynthDef(\laybackSnare, {
    arg amp = 0.35;
    var sig, env, noise, tone;

    env = EnvGen.kr(Env.perc(0.005, 0.25), doneAction: 2);

    // ボディ
    tone = SinOsc.ar(150, 0, amp * 0.4) * EnvGen.kr(Env.perc(0.005, 0.1));

    // ノイズ（少しロー寄り）
    noise = BPF.ar(WhiteNoise.ar(amp), 2000, 0.8) * EnvGen.kr(Env.perc(0.01, 0.2));
    noise = noise + LPF.ar(WhiteNoise.ar(amp * 0.3), 800) * EnvGen.kr(Env.perc(0.005, 0.15));

    sig = tone + noise;
    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: 控えめハイハット
// --------------------------------------------------
(
SynthDef(\softHat, {
    arg amp = 0.1, rel = 0.06;
    var sig, env;

    env = EnvGen.kr(Env.perc(0.002, rel), doneAction: 2);

    sig = HPF.ar(WhiteNoise.ar(amp), 8000);
    sig = LPF.ar(sig, 12000); // 耳に優しく
    sig = sig * env;
    sig = Pan2.ar(sig, Rand(-0.3, 0.3));

    Out.ar(0, sig);
}).add;
)

// ==================================================
// パターン定義
// ==================================================

// --------------------------------------------------
// セクションA: シューゲイザー的（静か）
// --------------------------------------------------

// theme A: ゆったりパッド
(
Pdef(\themeA,
    Pbind(
        \instrument, \shoegazePad,
        \scale, Scale.minor,
        \root, 2, // D
        \octave, 4,

        \degree, Pseq([
            [0, 2, 4],    // Dm
            [-1, 1, 3],   // C
            [3, 5, 7],    // G
            [2, 4, 6],    // F
        ], inf),

        \dur, 2, // 2拍で1コード
        \att, 0.4,
        \rel, 2.5,
        \amp, 0.12,
        \detune, 0.01,
        \reverbMix, 0.65,
        \pan, Pwhite(-0.3, 0.3),
    )
).quant_(4);
)

// lead A: 浮遊感のあるメロディ
(
Pdef(\leadA,
    Pbind(
        \instrument, \shoegazeLead,
        \scale, Scale.minor,
        \root, 2,
        \octave, 5,

        \degree, Pwrand([
            0, 2, 3, 4, 5, 7,
            \rest, \rest,
        ], [0.12, 0.12, 0.12, 0.12, 0.1, 0.1, 0.16, 0.16], inf),

        \dur, Pwrand([0.5, 0.75, 1, 1.5], [0.3, 0.25, 0.25, 0.2], inf),
        \att, 0.08,
        \rel, Pwhite(0.6, 1.2),
        \amp, Pwhite(0.1, 0.16),
        \pan, Pwhite(-0.5, 0.5),
        \reverbMix, 0.7,
        \delayMix, 0.45,
    )
).quant_(4);
)

// --------------------------------------------------
// セクションB: 重い（ベース・ドラム追加）
// --------------------------------------------------

// theme B: 少し音量上げ、グリット追加
(
Pdef(\themeB,
    Pbind(
        \instrument, \shoegazePad,
        \scale, Scale.minor,
        \root, 2,
        \octave, 4,

        \degree, Pseq([
            [0, 2, 4],
            [0, 2, 4],
            [3, 5, 7],
            [2, 4, 6],
        ], inf),

        \dur, 1, // 速めに
        \att, 0.2,
        \rel, 1.5,
        \amp, 0.15,
        \detune, 0.015,
        \reverbMix, 0.55,
        \pan, Pwhite(-0.4, 0.4),
    )
).quant_(4);
)

// lead B: よりアクティブ
(
Pdef(\leadB,
    Pbind(
        \instrument, \shoegazeLead,
        \scale, Scale.minor,
        \root, 2,
        \octave, 5,

        \degree, Pwrand([
            0, 2, 3, 4, 5, 7, 9,
            \rest,
        ], [0.15, 0.15, 0.12, 0.15, 0.12, 0.1, 0.08, 0.13], inf),

        \dur, Pwrand([0.25, 0.5, 0.75], [0.35, 0.4, 0.25], inf),
        \att, 0.05,
        \rel, Pwhite(0.5, 0.9),
        \amp, Pwhite(0.12, 0.18),
        \pan, Pwhite(-0.6, 0.6),
        \reverbMix, 0.6,
        \delayMix, 0.5,
    )
).quant_(4);
)

// ベースB: ヒップホップ的グルーヴ
(
Pdef(\bassB,
    Pbind(
        \instrument, \heavyBass,
        \scale, Scale.minor,
        \root, 2,
        \octave, 2,

        // ルート中心、時々動く
        \degree, Pseq([
            0, \rest, 0, \rest, 0, -2, 0, \rest,  // Dm (2小節分)
            3, \rest, 3, \rest, 3, 5, 3, \rest,   // G
            2, \rest, 2, 0, 2, \rest, 0, \rest,   // F
        ], inf),

        \dur, 0.5,
        \rel, Pwrand([0.4, 0.6, 0.8], [0.5, 0.35, 0.15], inf),
        \amp, 0.4,
    )
).quant_(4);
)

// ドラムB: ヒップホップ的ビート（遅め、重い）
(
Pdef(\drumsB,
    Ppar([
        // 808風キック
        Pbind(
            \instrument, \heavyKick,
            // ヒップホップ的配置: 1拍目と3拍目裏
            \dur, Pseq([1, 0.75, 0.75, 0.5, 1], inf),
            \amp, 0.55,
        ),

        // レイドバックスネア: 2, 4拍目
        Pbind(
            \instrument, \laybackSnare,
            \dur, Pseq([Rest(1), 1], inf),
            \amp, Pwhite(0.3, 0.38),
        ),

        // 控えめハイハット
        Pbind(
            \instrument, \softHat,
            \dur, 0.5,
            \rel, Pwrand([0.04, 0.08], [0.75, 0.25], inf),
            \amp, Pseq([0.08, 0.05, 0.07, 0.05], inf),
        ),
    ])
).quant_(4);
)

// ==================================================
// 展開コントロール
// ==================================================

// --------------------------------------------------
// A→B→A を手動で制御
// --------------------------------------------------

// ===== セクションA 開始 =====
// theme + lead のみ（静かなシューゲイザー）
(
">>> Section A: Shoegaze intro".postln;
Pdef(\themeA).play;
Pdef(\leadA).play;
)

// ===== セクションB 開始 =====
// ベース・ドラム追加（重い展開）
// 8〜16小節後に実行
(
">>> Section B: Heavy drop".postln;
Pdef(\themeA).stop;
Pdef(\leadA).stop;
Pdef(\themeB).play;
Pdef(\leadB).play;
Pdef(\bassB).play;
Pdef(\drumsB).play;
)

// ===== セクションA' 戻り =====
// 再びtheme + leadのみ（静かに戻る）
// さらに8〜16小節後に実行
(
">>> Section A': Return to calm".postln;
Pdef(\themeB).stop;
Pdef(\leadB).stop;
Pdef(\bassB).stop;
Pdef(\drumsB).stop;
Pdef(\themeA).play;
Pdef(\leadA).play;
)

// --------------------------------------------------
// 全部止める
// --------------------------------------------------
(
Pdef(\themeA).stop;
Pdef(\themeB).stop;
Pdef(\leadA).stop;
Pdef(\leadB).stop;
Pdef(\bassB).stop;
Pdef(\drumsB).stop;
)

CmdPeriod.run;

// --------------------------------------------------
// 録音
// --------------------------------------------------

// WAV形式に設定
s.recHeaderFormat = "wav";

// 録音開始
s.record;

// 録音停止
s.stopRecording;

// 保存先: C:\Users\index\Music\SuperCollider Recordings\

// --------------------------------------------------
// 自動展開（オプション）
// A(8小節) → B(16小節) → A'(8小節)
// テンポ120で1小節=2秒として計算
// --------------------------------------------------
(
var tempo = 120;
var beatDur = 60 / tempo;
var barDur = beatDur * 4;

">>> Auto arrangement starting...".postln;
">>> Tempo: 120 BPM".postln;

// A開始
fork {
    "Section A start".postln;
    Pdef(\themeA).play;
    Pdef(\leadA).play;

    // 8小節待つ
    (barDur * 8).wait;

    // B開始
    "Section B start (heavy drop)".postln;
    Pdef(\themeA).stop;
    Pdef(\leadA).stop;
    Pdef(\themeB).play;
    Pdef(\leadB).play;
    Pdef(\bassB).play;
    Pdef(\drumsB).play;

    // 16小節待つ
    (barDur * 16).wait;

    // A'開始
    "Section A' start (return)".postln;
    Pdef(\themeB).stop;
    Pdef(\leadB).stop;
    Pdef(\bassB).stop;
    Pdef(\drumsB).stop;
    Pdef(\themeA).play;
    Pdef(\leadA).play;

    // 8小節待つ
    (barDur * 8).wait;

    // 終了
    ">>> Arrangement complete".postln;
    Pdef(\themeA).stop;
    Pdef(\leadA).stop;
};
)
