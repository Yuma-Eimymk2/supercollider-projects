// テーマ + メインフレーズ
// ==========================================

s.boot;

// --------------------------------------------------
// SynthDef: ざらつき＆コーラス入りサイン波（下地用）
// --------------------------------------------------
(
SynthDef(\staccatoSine, {
    arg freq = 440, amp = 0.3, pan = 0, att = 0.01, rel = 0.1,
        noiseAmt = 0.08, chorusDepth = 0.3;
    var sig, env, chorus, noise;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    chorus = SinOsc.ar(freq * [0.995, 1, 1.005], 0, amp / 3);
    chorus = chorus + SinOsc.ar(
        freq * (1 + (SinOsc.kr([0.5, 0.7, 0.9]) * chorusDepth * 0.01)),
        0, amp * 0.15
    );
    sig = Mix(chorus);

    sig = sig + SinOsc.ar(freq * 2, 0, amp * 0.12);
    sig = sig + SinOsc.ar(freq * 0.5, 0, amp * 0.08);

    noise = LPF.ar(WhiteNoise.ar(noiseAmt), freq * 3);
    noise = noise * EnvGen.kr(Env.perc(att, rel * 0.5));
    sig = sig + noise;

    sig = sig * env;
    sig = Pan2.ar(sig, pan);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// SynthDef: メインフレーズ用（ピコピコ + リバーブ）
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
// テーマ（下地）: 固定パターンのループ
// 和音とリズムはシャッフルで決めて、それを繰り返す
// --------------------------------------------------
(
Pdef(\theme,
    Pbind(
        \instrument, \staccatoSine,
        \scale, Scale.dorian,
        \root, 2,
        \octave, 4,

        // 和音: シャッフルして固定ループ（16個）
        \degree, Pseq([
            Pshuf([
                [0, 2, 4], [0, 2, 5], [0, 3, 5], [-2, 0, 3],
                [0, 2, 4, 6], [0, 1, 4], [0, 4, 7], [-1, 2, 5],
                [0, 1, 5], [0, 3, 6], [0, 2, 3, 5],
                [0, 2, 4], [0, 3, 5], [-2, 0, 3], [0, 4, 7], [0, 2, 5],
            ], 1)
        ], inf),

        // リズム: シャッフルして固定ループ（16個）
        \dur, Pseq([
            Pshuf([
                0.25, 0.25, 0.375, 0.5,
                0.125, 0.25, 0.25, 0.375,
                0.5, 0.25, 0.125, 0.25,
                0.375, 0.25, 0.5, 0.25,
            ], 1)
        ], inf),

        \rel, Pwhite(0.08, 0.18),
        \amp, Pwhite(0.12, 0.22),
        \pan, Pwhite(-0.4, 0.4),
        \noiseAmt, Pwhite(0.04, 0.12),
        \chorusDepth, Pwhite(0.2, 0.5),
    )
).play;
)

// --------------------------------------------------
// メインフレーズ（リード）: こちらは不規則なまま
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
        \amp, Pwhite(0.15, 0.28),
        \pan, Pwhite(-0.5, 0.5),
        \reverbMix, Pwhite(0.35, 0.55),
        \noiseAmt, Pwhite(0.03, 0.08),
    )
).play;
)

// --------------------------------------------------
// 両方同時に再生
// --------------------------------------------------
(
Pdef(\theme).play;
Pdef(\lead).play;
)

// --------------------------------------------------
// 止めるとき
// --------------------------------------------------
Pdef(\theme).stop;
Pdef(\lead).stop;

// 全部止める
CmdPeriod.run;
