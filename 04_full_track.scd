// フルトラック: theme + lead + bass + drums
// ==========================================

s.boot;

// --------------------------------------------------
// SynthDef: テーマ用（インダストリアル）
// --------------------------------------------------
(
SynthDef(\staccatoSine, {
    arg freq = 440, amp = 0.3, pan = 0, att = 0.01, rel = 0.1,
        noiseAmt = 0.08, metallic = 0.3, grit = 0.2;
    var sig, env, noise, metal, distorted;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // ベースのサイン波
    sig = SinOsc.ar(freq, 0, amp * 0.5);

    // 金属的な倍音（非整数倍音でインハーモニック）
    metal = SinOsc.ar(freq * 1.73, 0, amp * metallic * 0.3);
    metal = metal + SinOsc.ar(freq * 2.41, 0, amp * metallic * 0.2);
    metal = metal + SinOsc.ar(freq * 3.17, 0, amp * metallic * 0.15);

    // リングモジュレーション（金属感）
    sig = sig + (sig * SinOsc.ar(freq * 0.71) * metallic * 0.4);

    sig = sig + metal;

    // ざらつき + 歪み
    noise = BPF.ar(WhiteNoise.ar(noiseAmt), freq * 2, 0.5);
    noise = noise * EnvGen.kr(Env.perc(att, rel * 0.3));
    sig = sig + noise;

    // 軽い歪み（クリッピング）
    distorted = (sig * (1 + grit * 3)).clip2(0.8) * 0.8;
    sig = (sig * (1 - grit)) + (distorted * grit);

    sig = sig * env;
    sig = Pan2.ar(sig, pan);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: リード用（ピコピコ + リバーブ）
// --------------------------------------------------
(
SynthDef(\leadPikoPiko, {
    arg freq = 440, amp = 0.25, pan = 0, att = 0.005, rel = 0.12,
        reverbMix = 0.4, noiseAmt = 0.05;
    var sig, env, dry, wet, noise;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    sig = SinOsc.ar(freq, 0, amp * 0.7);
    sig = sig + Pulse.ar(freq, 0.5, amp * 0.15);
    sig = sig + SinOsc.ar(freq * 2, 0, amp * 0.1);

    noise = HPF.ar(WhiteNoise.ar(noiseAmt), 2000);
    sig = sig + noise;

    sig = sig + SinOsc.ar(freq * (1 + (SinOsc.kr(4) * 0.003)), 0, amp * 0.2);

    dry = sig * env;
    dry = Pan2.ar(dry, pan);

    wet = FreeVerb.ar(dry, mix: 1, room: 0.7, damp: 0.3);

    Out.ar(0, (dry * (1 - reverbMix)) + (wet * reverbMix));
}).add;
)

// --------------------------------------------------
// SynthDef: ベース用（サブベース）
// --------------------------------------------------
(
SynthDef(\bass, {
    arg freq = 55, amp = 0.4, att = 0.01, rel = 0.3;
    var sig, env;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    sig = SinOsc.ar(freq, 0, amp);
    sig = sig + SinOsc.ar(freq * 2, 0, amp * 0.3); // 少し倍音
    sig = sig + LPF.ar(Saw.ar(freq, amp * 0.15), 200); // 少しだけSawで輪郭

    sig = sig * env;
    sig = Pan2.ar(sig, 0); // センター

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: ドラム - キック
// --------------------------------------------------
(
SynthDef(\kick, {
    arg amp = 0.5;
    var sig, env, pitchEnv;

    pitchEnv = EnvGen.kr(Env.perc(0.001, 0.1), levelScale: 50);
    env = EnvGen.kr(Env.perc(0.005, 0.4), doneAction: 2);

    sig = SinOsc.ar(55 + pitchEnv, 0, amp);
    sig = sig + LPF.ar(WhiteNoise.ar(amp * 0.3), 500) * EnvGen.kr(Env.perc(0.001, 0.03));

    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: ドラム - スネア
// --------------------------------------------------
(
SynthDef(\snare, {
    arg amp = 0.3;
    var sig, env, noise, tone;

    env = EnvGen.kr(Env.perc(0.005, 0.2), doneAction: 2);

    tone = SinOsc.ar(180, 0, amp * 0.5) * EnvGen.kr(Env.perc(0.005, 0.08));
    noise = HPF.ar(WhiteNoise.ar(amp), 1500) * EnvGen.kr(Env.perc(0.005, 0.15));

    sig = tone + noise;
    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: ドラム - ハイハット
// --------------------------------------------------
(
SynthDef(\hihat, {
    arg amp = 0.15, rel = 0.05;
    var sig, env;

    env = EnvGen.kr(Env.perc(0.002, rel), doneAction: 2);

    sig = HPF.ar(WhiteNoise.ar(amp), 7000);
    sig = sig * env;
    sig = Pan2.ar(sig, 0);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// テーマ（中間層）: 規則正しい + インダストリアル
// --------------------------------------------------
(
Pdef(\theme,
    Pbind(
        \instrument, \staccatoSine,
        \scale, Scale.dorian,
        \root, 2,
        \octave, 4,

        // 規則正しいコード進行（4小節ループ）
        \degree, Pseq([
            [0, 2, 4],    // Dm
            [0, 2, 4],    // Dm
            [3, 5, 7],    // G
            [2, 4, 6],    // F
        ], inf),

        // 少しグルーヴ: 8分ベース、たまに4分
        \dur, Pwrand([0.5, 0.25, 0.75], [0.7, 0.2, 0.1], inf),

        \rel, 0.14,
        \amp, 0.1,
        \pan, 0,

        // インダストリアル感（固定）
        \noiseAmt, 0.1,
        \metallic, 0.35,
        \grit, 0.2,
    )
).quant_(4);
)

// --------------------------------------------------
// ベース: ルート + 動きのあるフレーズ
// --------------------------------------------------
(
Pdef(\bass,
    Pbind(
        \instrument, \bass,
        \scale, Scale.dorian,
        \root, 2,
        \octave, 2,

        // ルート中心だけど動きを加える
        \degree, Pseq([
            // Dm（1小節）
            0, 0, 2, 0,
            // Dm（2小節）
            0, -2, 0, 2,
            // G（3小節）
            3, 3, 5, 3,
            // F（4小節）
            2, 2, 4, 0,
        ], inf),

        // 8分刻み
        \dur, 0.25,

        // オクターブも時々動かす
        \octave, Pseq([
            2, 2, 2, 2,
            2, 2, 2, 3,
            2, 2, 2, 2,
            2, 2, 3, 2,
        ], inf),

        \rel, Pwrand([0.2, 0.35], [0.6, 0.4], inf),
        \amp, 0.28,
    )
).quant_(4);
)

// --------------------------------------------------
// リード: 不規則（そのまま）
// --------------------------------------------------
(
Pdef(\lead,
    Pbind(
        \instrument, \leadPikoPiko,
        \scale, Scale.dorian,
        \root, 2,
        \octave, 5,

        \degree, Pwrand([
            0, 2, 3, 4, 5, 7,
            -2, -1,
            8, 9,
        ], [0.15, 0.15, 0.12, 0.12, 0.12, 0.1, 0.08, 0.06, 0.05, 0.05], inf),

        \dur, Pwrand([
            0.125, 0.25, 0.375, 0.5,
            Rest(0.25), Rest(0.5),
        ], [0.25, 0.3, 0.15, 0.1, 0.12, 0.08], inf),

        \rel, Pwhite(0.08, 0.15),
        \amp, Pwhite(0.15, 0.25),
        \pan, Pwhite(-0.5, 0.5),
        \reverbMix, Pwhite(0.35, 0.55),
        \noiseAmt, Pwhite(0.03, 0.08),
    )
).quant_(4);
)

// --------------------------------------------------
// ドラム: 打ち込みパターン
// --------------------------------------------------
(
Pdef(\drums,
    Ppar([
        // キック: 4つ打ち
        Pbind(
            \instrument, \kick,
            \dur, 0.5,
            \amp, 0.45,
        ),

        // スネア: 2, 4拍目
        Pbind(
            \instrument, \snare,
            \dur, Pseq([Rest(0.5), 0.5], inf),
            \amp, Pwhite(0.25, 0.32),
        ),

        // ハイハット: 8分刻み、たまにオープン
        Pbind(
            \instrument, \hihat,
            \dur, 0.25,
            \rel, Pwrand([0.03, 0.1], [0.8, 0.2], inf), // たまに長め
            \amp, Pseq([0.12, 0.08, 0.1, 0.08], inf), // アクセント
        ),
    ])
).quant_(4);
)

// --------------------------------------------------
// 全部再生
// --------------------------------------------------
(
Pdef(\theme).play;
Pdef(\bass).play;
Pdef(\lead).play;
Pdef(\drums).play;
)

// --------------------------------------------------
// 個別に止める
// --------------------------------------------------
Pdef(\theme).stop;
Pdef(\bass).stop;
Pdef(\lead).stop;
Pdef(\drums).stop;

// 全部止める
CmdPeriod.run;
