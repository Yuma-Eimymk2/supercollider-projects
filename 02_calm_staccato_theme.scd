// 落ち着いたサイン波のスタッカートテーマ
// ざらつき + コーラス + テンション和音
// ==========================================

s.boot;

// --------------------------------------------------
// SynthDef: ざらつき＆コーラス入りサイン波
// --------------------------------------------------
(
SynthDef(\staccatoSine, {
    arg freq = 440, amp = 0.3, pan = 0, att = 0.01, rel = 0.1,
        noiseAmt = 0.08, chorusDepth = 0.3;
    var sig, env, chorus, noise;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // コーラス: 微妙にデチューンした3つのオシレーター
    chorus = SinOsc.ar(freq * [0.995, 1, 1.005], 0, amp / 3);
    // LFOでさらに揺らす
    chorus = chorus + SinOsc.ar(
        freq * (1 + (SinOsc.kr([0.5, 0.7, 0.9]) * chorusDepth * 0.01)),
        0, amp * 0.15
    );
    sig = Mix(chorus);

    // 倍音
    sig = sig + SinOsc.ar(freq * 2, 0, amp * 0.12);
    sig = sig + SinOsc.ar(freq * 0.5, 0, amp * 0.08);

    // ざらつき: フィルタリングしたノイズを薄く足す
    noise = LPF.ar(WhiteNoise.ar(noiseAmt), freq * 3);
    noise = noise * EnvGen.kr(Env.perc(att, rel * 0.5)); // ノイズは早めに減衰
    sig = sig + noise;

    sig = sig * env;
    sig = Pan2.ar(sig, pan);

    Out.ar(0, sig);
}).add;
)

// --------------------------------------------------
// テーマ: テンション和音 + 不規則だけど制御されたフレーズ
// --------------------------------------------------
(
Pdef(\theme,
    Pbind(
        \instrument, \staccatoSine,
        \scale, Scale.dorian,
        \root, 2,  // D
        \octave, 4,

        // 和音: ルート + テンション（時々不協和音）
        \degree, Prand([
            // 基本的な和音（落ち着き）
            [0, 2, 4],        // Dm7的
            [0, 2, 5],        // Dm add6
            [0, 3, 5],        // Dm7 (11)
            [-2, 0, 3],       // 低めのボイシング

            // テンション入り（少し緊張感）
            [0, 2, 4, 6],     // Dm9
            [0, 1, 4],        // クラスター気味
            [0, 4, 7],        // 広いボイシング
            [-1, 2, 5],       // 半音含む

            // 不協和音寄り（スパイス）
            [0, 1, 5],        // m2 + P4
            [0, 3, 6],        // トライトーン含む
            [0, 2, 3, 5],     // 密集
        ], inf),

        // リズム: 不規則だけど拍子感は維持
        // Pwrandで重み付け - 短い音が多め、でも長いのも時々
        \dur, Pwrand([
            0.125,   // 16分
            0.25,    // 8分
            0.375,   // 付点8分
            0.5,     // 4分
            0.75,    // 付点4分
        ], [0.2, 0.35, 0.15, 0.2, 0.1], inf),

        // スタッカート
        \rel, Pwhite(0.08, 0.18),

        // 和音なので少し控えめに
        \amp, Pwhite(0.12, 0.22),

        // パンを揺らす
        \pan, Pwhite(-0.4, 0.4),

        // ざらつきとコーラスの量もランダムに
        \noiseAmt, Pwhite(0.04, 0.12),
        \chorusDepth, Pwhite(0.2, 0.5),
    )
).play;
)

// --------------------------------------------------
// SynthDef: メインフレーズ用（ピコピコ + リバーブ + ざらつき）
// --------------------------------------------------
(
SynthDef(\leadPikoPiko, {
    arg freq = 440, amp = 0.25, pan = 0, att = 0.005, rel = 0.12,
        reverbMix = 0.4, noiseAmt = 0.05;
    var sig, env, dry, wet, noise;

    env = EnvGen.kr(Env.perc(att, rel), doneAction: 2);

    // ピコピコ感: サイン波 + 少し矩形波
    sig = SinOsc.ar(freq, 0, amp * 0.7);
    sig = sig + Pulse.ar(freq, 0.5, amp * 0.15); // 矩形波で硬さ
    sig = sig + SinOsc.ar(freq * 2, 0, amp * 0.1); // オクターブ上

    // ざらつき
    noise = HPF.ar(WhiteNoise.ar(noiseAmt), 2000); // 高域ノイズ
    sig = sig + noise;

    // ピッチを微妙に揺らす（コーラス的）
    sig = sig + SinOsc.ar(freq * (1 + (SinOsc.kr(4) * 0.003)), 0, amp * 0.2);

    dry = sig * env;
    dry = Pan2.ar(dry, pan);

    // リバーブ
    wet = FreeVerb.ar(dry, mix: 1, room: 0.7, damp: 0.3);

    Out.ar(0, (dry * (1 - reverbMix)) + (wet * reverbMix));
}).add;
)

// --------------------------------------------------
// メインフレーズ: 1オクターブ上で絡む
// --------------------------------------------------
(
Pdef(\lead,
    Pbind(
        \instrument, \leadPikoPiko,
        \scale, Scale.dorian,
        \root, 2,  // D
        \octave, 5, // 1オクターブ上

        // 単音メロディ: 不規則だけどスケール内
        \degree, Pwrand([
            0, 2, 3, 4, 5, 7,  
            
                  // 基本のスケール音
            -2, -1,                   // 下に潜る
            8, 9,                     // 上に飛ぶ
        ], [0.15, 0.15, 0.12, 0.12, 0.12, 0.1, 0.08, 0.06, 0.05, 0.05], inf),

        // リズム: 不規則、時々休符
        \dur, Pwrand([
            0.125,    // 16分
            0.25,     // 8分
            0.375,    // 付点8分
            0.5,      // 4分
            Rest(0.25), // 休符（間を作る）
            Rest(0.5),
        ], [0.25, 0.3, 0.15, 0.1, 0.12, 0.08], inf),

        // 短めのリリースでピコピコ
        \rel, Pwhite(0.08, 0.15),

        // ダイナミクス
        \amp, Pwhite(0.15, 0.28),

        // パンを広めに
        \pan, Pwhite(-0.5, 0.5),

        // リバーブ多め
        \reverbMix, Pwhite(0.35, 0.55),

        // ざらつき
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